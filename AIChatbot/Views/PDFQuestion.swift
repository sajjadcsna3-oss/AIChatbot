import Foundation

struct PDFQuestion: Identifiable {
  let id = UUID()
  let isUser: Bool
  let text: String
}
