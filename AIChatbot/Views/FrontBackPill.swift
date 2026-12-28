import SwiftUI

struct FrontBackPill: View {
  let title: String
  let selected: Bool
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .semibold))
        .foregroundColor(selected ? .white : .appInk)
        .frame(width: 90, height: 40)
        .background {
          if selected {
            AppTheme.mainGradient
          } else {
            Color.clear
          }
        }
        .clipShape(Capsule())
    }
    .buttonStyle(.plain)
  }
}
