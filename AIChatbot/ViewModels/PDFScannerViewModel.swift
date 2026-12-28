import Combine
import SwiftUI

@MainActor final class PDFScannerViewModel: ObservableObject {
  let store: AppStore
  init(store: AppStore) { self.store = store }
  var document: PDFRecord? { store.pdf }
  var isBusy: Bool { store.isBusy }
  func importDocument(_ url: URL) async { await store.importPDF(url) }
  func ask(_ question: String) async { await store.askPDF(question) }
}
