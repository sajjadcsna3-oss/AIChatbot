import SwiftUI

struct PillAction: View {
  let icon: String
  let title: String
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 8) {
        Image(systemName: icon)
        Text(LocalizedStringKey(title)).fontWeight(.semibold)
      }
      .font(.system(size: 14)).foregroundColor(.appPurple)
      .padding(.horizontal, 20).frame(height: 40)
      .overlay(Capsule().stroke(Color.appPurple.opacity(0.3), lineWidth: 1))
    }
    .buttonStyle(.plain)
  }
}
