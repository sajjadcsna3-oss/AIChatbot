import SwiftUI

struct CoinScannerView: View {
  @EnvironmentObject var vm: CoinScannerViewModel
  var body: some View {
    if vm.step == .result, let result = vm.result {
      CoinResultView(result: result)
    } else {
      CoinLiveScanView()
    }
  }
}
