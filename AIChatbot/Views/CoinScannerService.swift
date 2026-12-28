// AI scan

import AppKit
import Foundation

enum CoinScannerService {
  static func identify(front: NSImage, back: NSImage?) async throws -> CoinResult {
    guard let frontBase64 = jpegBase64(front) else {
      throw ChatError.api(
        "Coin photo could not be converted to JPEG. Please upload a PNG or JPG image.")
    }
    var payload: [String: Any] = ["operation": "coin", "front": frontBase64]
    if let back, let backBase64 = jpegBase64(back) { payload["back"] = backBase64 }
    var (contentText, tokens) = try await AIProxyService.send(payload, timeout: 90)
    NotificationCenter.default.post(
      name: .apiUsageRecorded, object: nil, userInfo: ["tokens": tokens])
    if contentText.hasPrefix("```") {
      contentText =
        contentText
        .replacingOccurrences(of: "```json", with: "")
        .replacingOccurrences(of: "```", with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    guard let coinData = contentText.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: coinData),
      let dict = object as? [String: Any]
    else {
      throw ChatError.api(
        "The AI returned an unreadable coin result. Please scan again with a clearer photo.")
    }
    func s(_ key: String) -> String {
      (dict[key] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Unknown"
    }
    let confidence: Double = {
      if let number = dict["confidence"] as? Double { return number }
      if let number = dict["confidence"] as? Int { return Double(number) }
      if let text = (dict["confidence"] as? String)?.lowercased() {
        if let number = Double(text) { return number }
        if text.contains("high") { return 0.9 }
        if text.contains("medium") { return 0.6 }
        if text.contains("low") { return 0.25 }
      }
      return 0
    }()
    return CoinResult(
      country: s("country"), denomination: s("denomination"), year: s("year"),
      metal: s("metal"), weight: s("weight"), diameter: s("diameter"), value: s("value"),
      confidence: min(1, max(0, confidence)),
      issued: s("issued"), inCirculation: s("inCirculation"),
      composition: s("composition"), shape: s("shape"), edge: s("edge"),
      mint: s("mint"), obverse: s("obverse"), reverse: s("reverse"),
      about: (dict["about"] as? String) ?? ""
    )
  }

  // Resize image
  private static func jpegBase64(_ image: NSImage, maxDimension: CGFloat = 1024) -> String? {
    guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff)
    else { return nil }
    let w = CGFloat(rep.pixelsWide)
    let h = CGFloat(rep.pixelsHigh)
    guard w > 0, h > 0 else { return nil }
    let scale = min(1, maxDimension / max(w, h))
    let size = NSSize(width: w * scale, height: h * scale)
    let resized = NSImage(size: size)
    resized.lockFocus()
    NSGraphicsContext.current?.imageInterpolation = .high
    image.draw(in: NSRect(origin: .zero, size: size))
    resized.unlockFocus()
    guard let tiff2 = resized.tiffRepresentation,
      let rep2 = NSBitmapImageRep(data: tiff2),
      let data = rep2.representation(using: .jpeg, properties: [.compressionFactor: 0.8])
    else { return nil }
    return data.base64EncodedString()
  }
}
