import Combine
import SwiftUI

@MainActor final class ToolsViewModel: ObservableObject {
  let store: AppStore
  init(store: AppStore) { self.store = store }
  var isBusy: Bool { store.isBusy }
  func run(kind: String, prompt: String) async -> String? {
    await store.runTool(kind: kind, prompt: prompt)
  }
}
