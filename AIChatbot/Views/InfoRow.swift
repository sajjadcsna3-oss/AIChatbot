import SwiftUI

struct InfoRow: View {
  let text: String
  var body: some View {
    HStack {
      Text(LocalizedStringKey(text)).font(.system(size: 17, weight: .semibold)).foregroundColor(
        .appInk)
      Spacer()
    }
    .padding(.horizontal, 26).frame(maxWidth: .infinity, minHeight: 68).appCard()
  }
}
