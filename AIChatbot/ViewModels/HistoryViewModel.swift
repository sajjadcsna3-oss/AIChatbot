import Combine
import SwiftUI

@MainActor final class HistoryViewModel: ObservableObject {
  let store: AppStore
  init(store: AppStore) { self.store = store }
  var threads: [ChatThread] { store.threads }
  func delete(_ id: String) { store.deleteThread(id) }
  func pin(_ id: String) { store.togglePin(id) }
  func clear() { store.clearHistory() }
}
