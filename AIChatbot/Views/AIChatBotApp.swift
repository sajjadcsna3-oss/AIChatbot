import Combine
import SwiftUI

@main
struct AIChatbotApp: App {
  @StateObject private var appState: AppState
  @StateObject private var chatViewModel: ChatViewModel
  @StateObject private var toolsViewModel: ToolsViewModel
  @StateObject private var coinViewModel: CoinScannerViewModel
  @StateObject private var pdfViewModel: PDFScannerViewModel
  @StateObject private var historyViewModel: HistoryViewModel
  @StateObject private var settingsViewModel = SettingsViewModel()

  init() {
    let state = AppState()
    let history = HistoryViewModel()
    _appState = StateObject(wrappedValue: state)
    _historyViewModel = StateObject(wrappedValue: history)
    _coinViewModel = StateObject(wrappedValue: CoinScannerViewModel(appState: state))
    _pdfViewModel = StateObject(
      wrappedValue: PDFScannerViewModel(history: history, appState: state))
    _chatViewModel = StateObject(wrappedValue: ChatViewModel(appState: state, history: history))
    _toolsViewModel = StateObject(wrappedValue: ToolsViewModel(appState: state, history: history))
  }

  var body: some Scene {
    WindowGroup {
      RootView()
        .environmentObject(appState)
        .environmentObject(chatViewModel)
        .environmentObject(toolsViewModel)
        .environmentObject(coinViewModel)
        .environmentObject(pdfViewModel)
        .environmentObject(historyViewModel)
        .environmentObject(settingsViewModel)
        .frame(minWidth: 1100, minHeight: 700)
        .task { historyViewModel.startSync() }
    }
    .windowStyle(.hiddenTitleBar)
    .commands {
      CommandGroup(replacing: .newItem) {
        Button("New Chat") {
          chatViewModel.newChat()
          appState.menu = .chat
        }
        .keyboardShortcut("n", modifiers: .command)
      }
    }
  }
}

struct RootView: View {
  @EnvironmentObject var state: AppState

  var body: some View {
    ZStack {
      switch state.phase {
      case .splash:
        SplashView()
      case .onboarding:
        OnboardingFlowView()
      case .main:
        MainShellView()
      }
    }
    .animation(.easeInOut(duration: 0.3), value: state.phase)
    .environment(\.locale, state.appLocale)
    .environment(\.layoutDirection, state.appLanguage.isRightToLeft ? .rightToLeft : .leftToRight)
    .preferredColorScheme(
      state.appearance == "System" ? nil : (state.appearance == "Dark" ? .dark : .light))
  }
}
