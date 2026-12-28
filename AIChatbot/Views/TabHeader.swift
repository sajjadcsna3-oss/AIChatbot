import SwiftUI

struct TabHeader: View {
  let icon: String
  let title: String
  let subtitle: String
  var assetName: String? = nil
  var body: some View {
    HStack(spacing: 18) {
      Group {
        if let assetName {
          Image(assetName).resizable().interpolation(.high).scaledToFit().padding(7)
        } else {
          Image(systemName: icon).font(.system(size: 26)).foregroundColor(.appPurple)
        }
      }
      .frame(width: 66, height: 66)
      .background(assetName == nil ? Color.appPurpleSoft : Color.clear)
      .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
      VStack(alignment: .leading, spacing: 4) {
        Text(LocalizedStringKey(title)).font(.system(size: 34, weight: .bold)).foregroundColor(
          .appInk)
        Text(LocalizedStringKey(subtitle)).font(.system(size: 15)).foregroundColor(.appMuted)
      }
      Spacer()
    }
  }
}

struct BackButton: View {
  let title: String
  let action: () -> Void

  init(_ title: String = "Back", action: @escaping () -> Void) {
    self.title = title
    self.action = action
  }

  var body: some View {
    Button(action: action) {
      HStack(spacing: 7) {
        Image(systemName: "chevron.left")
        Text(title)
      }
      .font(.system(size: 14, weight: .semibold))
      .foregroundColor(.appPurple)
      .padding(.horizontal, 16)
      .frame(height: 40)
      .background(Color.appPurpleSoft)
      .clipShape(Capsule())
    }
    .buttonStyle(.plain)
  }
}
