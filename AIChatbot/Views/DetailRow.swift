import SwiftUI

struct DetailRow: View {
  let icon: String
  let label: String
  let value: String
  var body: some View {
    HStack {
      Image(systemName: icon).foregroundColor(.appPurple).frame(width: 28)
      Text(LocalizedStringKey(label)).font(.system(size: 16)).foregroundColor(.appMuted)
      Spacer()
      Text(value).font(.system(size: 16, weight: .semibold)).foregroundColor(.appInk)
    }
    .padding(.horizontal, 20).padding(.vertical, 12)
    Divider().padding(.leading, 20)
  }
}
