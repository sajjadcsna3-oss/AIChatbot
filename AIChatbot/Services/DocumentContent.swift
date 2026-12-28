import Foundation

struct ChatAttachment: Codable, Equatable {
  let name: String
  let text: String
  var notice: String? = nil

  var context: String { DocumentContent.context(text, name: name) }
}

enum DocumentContent {
  static let maximumFileBytes = 20 * 1024 * 1024
  static let maximumPages = 100
  static let maximumCharacters = 100_000
  static let maximumMessageCharacters = 12_000

  enum ReadError: LocalizedError {
    case fileTooLarge, tooManyPages, textTooLong, unreadable, noText
    var errorDescription: String? {
      switch self {
      case .fileTooLarge: "Choose a file smaller than 20 MB."
      case .tooManyPages: "Choose a PDF with 100 pages or fewer, or split it into smaller files."
      case .textTooLong:
        "This document contains more than 100,000 characters. Split it into smaller files so every section can be read."
      case .unreadable: "This file could not be read. Check that it is downloaded and unlocked."
      case .noText: "No readable text was found. Try a clearer scan or a PDF with selectable text."
      }
    }
  }

  static func validateFile(_ url: URL) throws {
    let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
    guard size <= maximumFileBytes else { throw ReadError.fileTooLarge }
  }

  static func validateText(_ text: String) throws {
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      throw ReadError.noText
    }
    guard text.count <= maximumCharacters else { throw ReadError.textTooLong }
  }

  // Full content
  static func context(_ text: String, name: String) -> String {
    var sections: [String] = []
    var start = text.startIndex
    while start < text.endIndex {
      let end = text.index(start, offsetBy: 4_000, limitedBy: text.endIndex) ?? text.endIndex
      sections.append(String(text[start..<end]))
      start = end
    }
    return "File: \(name)\n"
      + sections.enumerated().map {
        "[Section \($0.offset + 1) of \(sections.count)]\n\($0.element)"
      }.joined(separator: "\n\n")
  }

  static func appendingDictation(_ transcript: String, to draft: String) -> String {
    guard !transcript.isEmpty else { return draft }
    let separator = draft.isEmpty || draft.last?.isWhitespace == true ? "" : " "
    return draft + separator + transcript
  }
}
