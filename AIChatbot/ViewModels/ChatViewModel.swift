import Combine
import SwiftUI

@MainActor final class ChatViewModel: ObservableObject {
  let store: AppStore
  init(store: AppStore) { self.store = store }
  var threads: [ChatThread] { store.threads }
  var activeThread: ChatThread? { store.activeThread }
  func newChat() { store.newThread() }
  func send(_ text: String) async { await store.sendChat(text) }
}
