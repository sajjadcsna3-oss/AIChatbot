import CoreText
import Foundation
import PDFKit
import UIKit
import Vision

enum PDFService {
  struct ReadResult {
    let text: String
    let pages: Int
    let unreadablePages: Int
    var notice: String? {
      unreadablePages == 0
        ? nil : "\(unreadablePages) page(s) had no readable text. Answers use the remaining pages."
    }
  }

  static func readDocument(from url: URL) async throws -> ReadResult {
    try DocumentContent.validateFile(url)
    return try await withCheckedThrowingContinuation { continuation in
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          guard let document = PDFDocument(url: url), !document.isLocked else {
            throw DocumentContent.ReadError.unreadable
          }
          guard document.pageCount <= DocumentContent.maximumPages else {
            throw DocumentContent.ReadError.tooManyPages
          }
          var pages: [String] = []
          var unreadable = 0
          var count = 0
          for index in 0..<document.pageCount {
            let content: String = try autoreleasepool {
              guard let page = document.page(at: index) else { return "" }
              let selectable = page.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
              if !selectable.isEmpty { return selectable }
              let image = page.thumbnail(of: CGSize(width: 1600, height: 2200), for: .mediaBox)
              guard let cgImage = image.cgImage else { return "" }
              let request = VNRecognizeTextRequest()
              request.recognitionLevel = .accurate
              request.usesLanguageCorrection = true
              request.automaticallyDetectsLanguage = true
              try VNImageRequestHandler(cgImage: cgImage).perform([request])
              return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: "\n")
            }
            if content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
              unreadable += 1
            } else {
              let labelled = "[Page \(index + 1)]\n" + content
              count += labelled.count + 2
              guard count <= DocumentContent.maximumCharacters else {
                throw DocumentContent.ReadError.textTooLong
              }
              pages.append(labelled)
            }
          }
          let text = pages.joined(separator: "\n\n")
          try DocumentContent.validateText(text)
          continuation.resume(
            returning: ReadResult(
              text: text, pages: document.pageCount, unreadablePages: unreadable))
        } catch { continuation.resume(throwing: error) }
      }
    }
  }

  static func extractiveSummary(_ text: String) -> String {
    let sentences = text.replacingOccurrences(of: "\n", with: " ").split(whereSeparator: {
      ".!?".contains($0)
    })
    return sentences.prefix(5).map {
      String($0).trimmingCharacters(in: .whitespacesAndNewlines) + "."
    }.joined(separator: " ")
  }

  static func localAnswer(question: String, text: String) -> String {
    let words = Set(
      question.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init).filter {
        $0.count > 3
      })
    let lines = text.components(separatedBy: .newlines).filter { line in
      words.contains { line.lowercased().contains($0) }
    }
    return lines.isEmpty
      ? "I could not find a matching passage in this document."
      : lines.prefix(3).joined(separator: "\n")
  }

  static func exportPlainText(_ text: String) throws -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(
      "document-\(UUID().uuidString).txt")
    try text.write(to: url, atomically: true, encoding: .utf8)
    return url
  }

  static func exportText(_ text: String, title: String) -> URL? {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(
      "\(UUID().uuidString).pdf")
    let page = CGRect(x: 0, y: 0, width: 595, height: 842)
    let renderer = UIGraphicsPDFRenderer(bounds: page)
    let paragraph = NSMutableParagraphStyle()
    paragraph.lineBreakMode = .byWordWrapping
    paragraph.paragraphSpacing = 8
    let contents = NSMutableAttributedString(
      string: title + "\n\n" + text,
      attributes: [
        .font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.darkGray,
        .paragraphStyle: paragraph,
      ])
    contents.addAttributes(
      [.font: UIFont.boldSystemFont(ofSize: 20), .foregroundColor: UIColor.black],
      range: NSRange(location: 0, length: (title as NSString).length))
    let framesetter = CTFramesetterCreateWithAttributedString(contents)
    var position = 0
    do {
      try renderer.writePDF(to: url) { context in
        repeat {
          context.beginPage()
          let path = CGPath(rect: page.insetBy(dx: 42, dy: 42), transform: nil)
          let frame = CTFramesetterCreateFrame(
            framesetter, CFRange(location: position, length: 0), path, nil)
          let visible = CTFrameGetVisibleStringRange(frame)
          guard visible.length > 0 else { break }
          let cg = context.cgContext
          cg.saveGState()
          cg.textMatrix = .identity
          cg.translateBy(x: 0, y: page.height)
          cg.scaleBy(x: 1, y: -1)
          CTFrameDraw(frame, cg)
          cg.restoreGState()
          position += visible.length
        } while position < contents.length
      }
      guard position == contents.length else { return nil }
      return url
    } catch { return nil }
  }

}
