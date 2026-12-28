import SwiftUI

struct SyncStartView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var settingsVM: SettingsViewModel
  @EnvironmentObject var historyVM: HistoryViewModel

  var body: some View {
    OnboardingShell(
      step: 4, title: "Sync it. Start it.",
      subtitle: "Connect once, then start chatting.",
      buttonTitle: "Start chatting",
      action: { state.finishOnboarding() }
    ) {
      InfoRow(text: "ChatGPT API — \(settingsVM.apiStatus)")
      InfoRow(
        text: historyVM.isConnected
          ? "History sync — connected"
          : (historyVM.syncError.map { "History sync — \($0)" } ?? "History sync — connecting"))
      HStack {
        Text("Morning reminder — 07:30 \(state.morningReminderEnabled ? "On" : "Off")")
          .font(.system(size: 17, weight: .semibold)).foregroundColor(.appInk)
        Spacer()
        ToggleSwitch(
          isOn: Binding(
            get: { state.morningReminderEnabled },
            set: { state.setMorningReminder($0) }))
      }
      .padding(.horizontal, 26).frame(maxWidth: .infinity, minHeight: 68).appCard()
      InfoRow(text: "Your chosen tools can be changed from Settings and Tools.")
    }
    .onAppear { settingsVM.checkAPIStatus() }
  }
}
