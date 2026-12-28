import Foundation
import ImageIO
import UIKit
import Vision

enum OCRService {
  static func recognize(_ image: UIImage) async throws -> String {
    guard let cgImage = image.cgImage else { throw AppError.invalidImage }
    let orientation = cgImageOrientation(for: image.imageOrientation)
    return try await withCheckedThrowingContinuation { continuation in
      DispatchQueue.global(qos: .userInitiated).async {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        do {
          try VNImageRequestHandler(cgImage: cgImage, orientation: orientation).perform([request])
          let lines = request.results?.compactMap { $0.topCandidates(1).first?.string } ?? []
          continuation.resume(returning: lines.joined(separator: "\n"))
        } catch { continuation.resume(throwing: error) }
      }
    }
  }

  private static func cgImageOrientation(for orientation: UIImage.Orientation)
    -> CGImagePropertyOrientation
  {
    switch orientation {
    case .up: .up
    case .down: .down
    case .left: .left
    case .right: .right
    case .upMirrored: .upMirrored
    case .downMirrored: .downMirrored
    case .leftMirrored: .leftMirrored
    case .rightMirrored: .rightMirrored
    @unknown default: .up
    }
  }
}
