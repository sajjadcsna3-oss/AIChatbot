import SwiftUI

struct MainShellView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var settingsVM: SettingsViewModel
  var body: some View {
    ZStack {
      ScreenBackground()
      HStack(spacing: 0) {
        SidebarView()
        Group {
          if settingsVM.showSubscription {
            SubscriptionView()
          } else {
            switch state.menu {
            case .chat: ChatTabView()
            case .tools: ToolsView()
            case .coinScanner: CoinScannerView()
            case .pdfScanner: PDFScannerView()
            case .history: HistoryView()
            case .settings: SettingsView()
            }
          }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
  }
}
