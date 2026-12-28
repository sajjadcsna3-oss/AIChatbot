import SwiftUI

struct HowRow: View {
  let number: Int
  let icon: String
  let text: String
  var body: some View {
    HStack(spacing: 14) {
      Text("\(number)").font(.system(size: 15, weight: .bold)).foregroundColor(.appPurple)
        .frame(width: 36, height: 36).background(Color.appPurpleSoft).clipShape(Circle())
      Image(systemName: icon).foregroundColor(.appPurple)
      Text(LocalizedStringKey(text)).font(.system(size: 15)).foregroundColor(.appInk)
    }
  }
}
