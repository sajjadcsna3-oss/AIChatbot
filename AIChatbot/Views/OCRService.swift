/// Local OCR

import AppKit
import Foundation
import Vision

enum OCRService {
  static func recognizeText(in url: URL) async -> String? {
    guard let image = NSImage(contentsOf: url),
      let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    else { return nil }
    return await withCheckedContinuation { cont in
      let request = VNRecognizeTextRequest { req, _ in
        let text = (req.results as? [VNRecognizedTextObservation])?
          .compactMap { $0.topCandidates(1).first?.string }
          .joined(separator: "\n")
        cont.resume(returning: text)
      }
      request.recognitionLevel = .accurate
      let handler = VNImageRequestHandler(cgImage: cg, options: [:])
      do { try handler.perform([request]) } catch { cont.resume(returning: nil) }
    }
  }
}
