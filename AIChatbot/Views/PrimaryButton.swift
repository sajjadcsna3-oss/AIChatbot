import SwiftUI

struct PrimaryButton: View {
  let title: String
  var width: CGFloat = 270
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      Text(LocalizedStringKey(title))
        .font(.system(size: 14, weight: .semibold))
        .foregroundColor(.white)
        .frame(width: width, height: 50)
        .background(AppTheme.mainGradient)
        .clipShape(Capsule())
        .shadow(color: Color.appPurple.opacity(0.3), radius: 10, y: 5)
    }
    .buttonStyle(.plain)
  }
}
