import SwiftUI

struct SettingsRow: View {
  let icon: String
  let title: String
  let detail: String
  var showsDisclosure = true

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
      if showsDisclosure {
        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
          .foregroundColor(.appMuted)
      }
    }
    .padding(.vertical, 14)
    .frame(maxWidth: .infinity, alignment: .leading)
    .contentShape(Rectangle())
    Divider()
  }
}
