import SwiftUI

struct ToolRunButton: View {
  @EnvironmentObject var toolsVM: ToolsViewModel
  let title: String
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .semibold)).foregroundColor(
        .white
      )
      .padding(.horizontal, 24).frame(height: 48).background(AppTheme.mainGradient).clipShape(
        Capsule()
      )
      .opacity(toolsVM.isToolRunning ? 0.5 : 1)
    }
    .buttonStyle(.plain).disabled(toolsVM.isToolRunning)
  }
}
