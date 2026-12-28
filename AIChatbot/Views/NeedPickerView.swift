import SwiftUI

struct NeedPickerView: View {
  @EnvironmentObject var state: AppState
  let onContinue: () -> Void
  @State private var selected = 0
  private let options = ["Chat with AI", "Scan a coin", "Scan a PDF", "Summarize text"]

  var body: some View {
    OnboardingShell(
      step: 2, title: "What do you need?",
      subtitle: "Pick one to start. You can change this later.",
      buttonTitle: "Continue",
      action: {
        state.chosenNeed = selected
        onContinue()
      },
      content: {
        ForEach(options.indices, id: \.self) { i in
          OptionRow(title: options[i], selected: selected == i) { selected = i }
        }
      }
    )
  }
}
