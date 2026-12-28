import Combine
import SwiftUI

@MainActor
final class ChatViewModel: ObservableObject {
  @Published var messages: [ChatMessage] = []
  @Published var isSending = false
  @Published var lastError: String?

  private let appState: AppState
  private let history: HistoryViewModel
  private var currentHistoryID = UUID()
  private var countedCurrentChat = false

  init(appState: AppState, history: HistoryViewModel) {
    self.appState = appState
    self.history = history
  }

  func newChat() {
    messages = []
    lastError = nil
    currentHistoryID = UUID()
    countedCurrentChat = false
  }

  func send(_ raw: String) {
    let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty, !isSending else { return }
    messages.append(ChatMessage(isUser: true, text: text))
    ask(text)
  }

  func sendPrompt(_ text: String) { send(text) }

  func regenerate() {
    guard !isSending, let lastUser = messages.last(where: { $0.isUser }) else { return }
    if messages.last?.isUser == false { messages.removeLast() }
    ask(lastUser.text)
  }

  private func ask(_ text: String) {
    isSending = true
    lastError = nil
    let history = messages
    Task {
      do {
        let languagePrompt =
          appState.language == "Urdu"
          ? "Reply in Urdu unless the user asks for another language." : nil
        let reply = try await ChatAPIService.reply(history: history, systemPrompt: languagePrompt)
        messages.append(ChatMessage(isUser: false, text: reply))
        if !countedCurrentChat {
          appState.totalChats += 1
          countedCurrentChat = true
        }
        if appState.saveHistory {
          self.history.save(
            id: currentHistoryID,
            title: messages.first(where: { $0.isUser })?.text ?? "Chat",
            source: "Chat", detail: reply, messages: messages)
        }
      } catch {
        lastError = error.localizedDescription
      }
      isSending = false
    }
  }
}
