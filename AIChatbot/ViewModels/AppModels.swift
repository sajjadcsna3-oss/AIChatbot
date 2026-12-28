import Foundation

struct ChatMessage: Codable, Identifiable, Equatable {
  var id = UUID().uuidString
  var role: String
  var text: String
  var date = Date()
  var attachment: ChatAttachment? = nil
}

struct ChatThread: Codable, Identifiable, Equatable {
  var id = UUID().uuidString
  var title: String
  var messages: [ChatMessage] = []
  var updatedAt = Date()
  var pinned = false
}

struct ChatFailure {
  let threadID: String
  let messageID: String
  let message: String
}

struct PDFRecord: Codable, Equatable {
  var id = UUID().uuidString
  var summaryIsAI = false
  var extractionNotice: String? = nil
  var name: String
  var pages: Int
  var text: String
  var summary: String
  var questions: [ChatMessage] = []
}

enum AppError: LocalizedError {
  case noDocumentText
  case invalidImage
  case serviceUnavailable
  case invalidResponse

  var errorDescription: String? {
    switch self {
    case .noDocumentText: "This PDF has no selectable text. Try a scanned page with OCR."
    case .invalidImage: "Please choose a clear image and try again."
    case .serviceUnavailable: "AI service is not configured yet. Your local tools still work."
    case .invalidResponse: "The AI service returned an unexpected answer."
    }
  }
}
