import Foundation

struct SavedChat: Identifiable, Codable {
  let id: UUID
  let title: String
  let date: Date
  let source: String
  let detail: String
  let messages: [ChatMessage]?
  let coin: CoinResult?

  init(
    id: UUID = UUID(), title: String, date: Date, source: String, detail: String,
    messages: [ChatMessage]? = nil, coin: CoinResult? = nil
  ) {
    self.id = id
    self.title = title
    self.date = date
    self.source = source
    self.detail = detail
    self.messages = messages
    self.coin = coin
  }

  var relativeDate: String {
    let d = Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
    if d <= 0 { return "Today" }
    if d == 1 { return "Yesterday" }
    return "\(d) days ago"
  }
}
