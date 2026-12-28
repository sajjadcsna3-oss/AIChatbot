import SwiftUI

struct UserBubble: View {
  let text: String
  var body: some View {
    HStack(spacing: 14) {
      Text(text).font(.system(size: 17)).foregroundColor(.appInk)
        .padding(.horizontal, 28).padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appSurface.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color.appPurple.opacity(0.08), radius: 10, y: 4)
      Image(systemName: "person.fill").font(.system(size: 22)).foregroundColor(.appPurple)
        .frame(width: 56, height: 56).background(Color.appPurpleSoft).clipShape(Circle())
    }
  }
}
