import Foundation

struct ChatConversation: Identifiable {
  let id = UUID()
  let title: String
  let date: Date
  let source: String
  var messages: [ChatMessage]
}
