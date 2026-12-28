import SwiftUI

struct ThinkingRow: View {
  var body: some View {
    HStack(spacing: 16) {
      RobotAvatar(size: 56)
      HStack(spacing: 10) {
        ProgressView().controlSize(.small)
        Text("Thinking...").foregroundColor(.appMuted)
      }
      .padding(.horizontal, 24).frame(height: 56).appCard()
      Spacer()
    }
  }
}
