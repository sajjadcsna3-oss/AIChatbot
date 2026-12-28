import AppKit
import Foundation
import PDFKit
import Vision

enum PDFService {
  static func extractText(from url: URL) -> String {
    guard let doc = PDFDocument(url: url) else { return "" }
    return (0..<doc.pageCount).compactMap { doc.page(at: $0)?.string }.joined(separator: "\n")
  }

  /// On-device OCR
  static func extractTextWithOCR(from url: URL) async -> String {
    await withCheckedContinuation { continuation in
      DispatchQueue.global(qos: .userInitiated).async {
        guard let document = PDFDocument(url: url) else {
          continuation.resume(returning: "")
          return
        }
        var pages: [String] = []
        for index in 0..<document.pageCount {
          guard let page = document.page(at: index) else { continue }
          let selectable = page.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
          if !selectable.isEmpty {
            pages.append(selectable)
            continue
          }
          let image = page.thumbnail(of: NSSize(width: 1800, height: 2400), for: .mediaBox)
          guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            continue
          }
          let request = VNRecognizeTextRequest()
          request.recognitionLevel = .accurate
          request.usesLanguageCorrection = true
          request.recognitionLanguages = ["en-US", "ur-PK"]
          let handler = VNImageRequestHandler(cgImage: cg)
          if (try? handler.perform([request])) != nil {
            let recognized = (request.results ?? [])
              .compactMap { $0.topCandidates(1).first?.string }
              .joined(separator: "\n")
            if !recognized.isEmpty { pages.append(recognized) }
          }
        }
        continuation.resume(returning: pages.joined(separator: "\n\n"))
      }
    }
  }

  static func pageCount(of url: URL) -> Int {
    PDFDocument(url: url)?.pageCount ?? 0
  }

  static func fileSizeText(of url: URL) -> String {
    let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
    return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
  }

  static func makeHistoryPDF(chats: [SavedChat]) -> PDFDocument {
    let lines = chats.map { "• \($0.title) — \($0.source) (\($0.relativeDate))\n  \($0.detail)" }
    return makeTextPDF(
      title: "AI CHATBOT: Ask AI BOT — Saved Activity", body: lines.joined(separator: "\n\n"))
  }

  static func makeTextPDF(title: String, body: String) -> PDFDocument {
    let attributes: [NSAttributedString.Key: Any] = [
      .font: NSFont.systemFont(ofSize: 14),
      .foregroundColor: NSColor.black,
    ]
    let width: CGFloat = 528
    var lines: [String] = []
    for paragraph in (title + "\n\n" + body).components(separatedBy: "\n") {
      var line = ""
      for word in paragraph.split(separator: " ", omittingEmptySubsequences: false) {
        let candidate = line.isEmpty ? String(word) : line + " " + word
        if !line.isEmpty
          && NSAttributedString(string: candidate, attributes: attributes).size().width > width
        {
          lines.append(line)
          line = String(word)
        } else {
          line = candidate
        }
      }
      lines.append(line)
    }

    let document = PDFDocument()
    for start in stride(from: 0, to: lines.count, by: 38) {
      let end = min(start + 38, lines.count)
      let pageText = lines[start..<end].joined(separator: "\n")
      let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 612, height: 792))
      textView.textContainerInset = NSSize(width: 42, height: 42)
      textView.isEditable = false
      textView.backgroundColor = .white
      textView.textStorage?.setAttributedString(
        NSAttributedString(string: pageText, attributes: attributes))
      let pageData = textView.dataWithPDF(inside: textView.bounds)
      if let page = PDFDocument(data: pageData)?.page(at: 0) {
        document.insert(page, at: document.pageCount)
      }
    }
    return document
  }
}
