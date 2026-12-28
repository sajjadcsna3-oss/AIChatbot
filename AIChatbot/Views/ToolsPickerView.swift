import SwiftUI

struct ToolsPickerView: View {
  @EnvironmentObject var state: AppState
  let onContinue: () -> Void

  var body: some View {
    OnboardingShell(
      step: 3, title: "Choose your tools",
      subtitle: "These tools will appear in the Tools tab.",
      buttonTitle: "Continue", action: onContinue
    ) {
      ForEach(AppState.toolTitles.indices, id: \.self) { i in
        HStack {
          Text(LocalizedStringKey(AppState.toolTitles[i])).font(
            .system(size: 17, weight: .semibold)
          )
          .foregroundColor(.appInk)
          Spacer()
          ToggleSwitch(isOn: $state.enabledTools[i])
        }
        .padding(.horizontal, 26)
        .frame(maxWidth: .infinity, minHeight: 68)
        .appCard()
      }
    }
  }
}
