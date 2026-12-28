import SwiftUI

struct SettingsToggleRow: View {
  let icon: String
  let title: String
  let detail: String
  @Binding var isOn: Bool
  var isDisabled = false

  var body: some View {
    HStack(spacing: 14) {
      Image(systemName: icon).foregroundColor(.appPurple).frame(width: 40, height: 40)
        .background(Color.appPurpleSoft).clipShape(Circle())
      VStack(alignment: .leading, spacing: 2) {
        Text(LocalizedStringKey(title)).font(.system(size: 16, weight: .semibold)).foregroundColor(
          .appInk)
        Text(detail).font(.system(size: 13)).foregroundColor(.appMuted).lineLimit(1)
      }
      Spacer()
      ToggleSwitch(isOn: $isOn)
        .disabled(isDisabled)
    }
    .padding(.vertical, 14)
    .frame(maxWidth: .infinity, alignment: .leading)
    .opacity(isDisabled ? 0.55 : 1)
    Divider()
  }
}
