import SwiftUI

struct OnboardingFlowView: View {
  @State private var step = 1
  var body: some View {
    Group {
      switch step {
      case 1: WelcomeView { step = 2 }
      case 2: NeedPickerView { step = 3 }
      case 3: ToolsPickerView { step = 4 }
      default: SyncStartView()
      }
    }
    .animation(.easeInOut(duration: 0.25), value: step)
  }
}
