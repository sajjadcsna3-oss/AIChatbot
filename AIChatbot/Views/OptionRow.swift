import SwiftUI

struct OptionRow: View {
  let title: String
  let selected: Bool
  let action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 16) {
        Circle().fill(selected ? Color.appPurple : Color.appPurpleSoft)
          .frame(width: 26, height: 26)
        Text(LocalizedStringKey(title)).font(.system(size: 17, weight: .semibold)).foregroundColor(
          .appInk)
        Spacer()
      }
      .padding(.horizontal, 26)
      .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
      .appCard()
      .overlay(
        RoundedRectangle(cornerRadius: 22, style: .continuous)
          .stroke(selected ? Color.appPurple : Color.clear, lineWidth: 2))
    }
    .buttonStyle(.plain)
  }
}
