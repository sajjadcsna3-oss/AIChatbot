import SwiftUI

struct StatCard: View {
  let icon: String
  let tint: Color
  let title: String
  let value: String
  let note: String
  var noteColor: Color = .appMuted
  let bars: [CGFloat]

  var body: some View {
    HStack(alignment: .bottom) {
      VStack(alignment: .leading, spacing: 6) {
        HStack(spacing: 8) {
          Image(systemName: icon).foregroundColor(tint)
          Text(LocalizedStringKey(title)).font(.system(size: 11, weight: .semibold))
            .foregroundColor(.appMuted)
        }
        Text(value).font(.system(size: 30, weight: .bold)).foregroundColor(.appInk)
          .lineLimit(1).minimumScaleFactor(0.6)
        Text(LocalizedStringKey(note)).font(.system(size: 11, weight: .medium)).foregroundColor(
          noteColor)
      }
      Spacer(minLength: 8)
      HStack(alignment: .bottom, spacing: 4) {
        ForEach(bars.indices, id: \.self) { i in
          RoundedRectangle(cornerRadius: 3).fill(tint.opacity(0.35 + 0.2 * Double(i)))
            .frame(width: 8, height: 44 * bars[i])
        }
      }
    }
    .padding(18).frame(maxWidth: .infinity, minHeight: 116).appCard()
  }
}
