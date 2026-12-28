import SwiftUI

struct SidebarRow: View {
  let item: AppMenu
  let selected: Bool
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 14) {
        Image(item.assetName)
          .resizable()
          .renderingMode(selected ? .template : .original)
          .scaledToFit()
          .foregroundColor(selected ? .white : Color.appInk.opacity(0.75))
          .scaleEffect(selected ? 1.12 : 1)
          .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
          .frame(width: 34, height: 34)
        Text(LocalizedStringKey(item.rawValue)).font(
          .system(size: 16, weight: selected ? .semibold : .regular))
        Spacer()
      }
      .foregroundColor(selected ? Color.white : Color.appInk.opacity(0.75))
      .padding(.horizontal, 16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .frame(height: 48)
      .background {
        if selected {
          RoundedRectangle(cornerRadius: 18, style: .continuous).fill(AppTheme.mainGradient)
            .shadow(color: Color.appPurple.opacity(0.3), radius: 8, y: 4)
        }
      }
    }
    .buttonStyle(.plain)
  }
}
