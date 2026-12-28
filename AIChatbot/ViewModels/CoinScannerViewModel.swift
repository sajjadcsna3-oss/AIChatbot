import Combine
import SwiftUI
import UIKit

@MainActor final class CoinScannerViewModel: ObservableObject {
  let store: AppStore
  init(store: AppStore) { self.store = store }
  var result: CoinResult? { store.coin }
  var isBusy: Bool { store.isBusy }
  func scan(front: UIImage, back: UIImage? = nil) async { await store.scanCoin(front, back: back) }
  func save() { store.saveCoin() }
}
