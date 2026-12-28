import SwiftUI

struct ToolCard: View {
  let tool: ToolKind
  let action: () -> Void
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Image(tool.assetName)
        .resizable()
        .interpolation(.high)
        .scaledToFit()
        .frame(width: 64, height: 64, alignment: .leading)
      Text(LocalizedStringKey(tool.title)).font(.system(size: 18, weight: .bold)).foregroundColor(
        .appInk)
      Text(LocalizedStringKey(tool.subtitle)).font(.system(size: 14)).foregroundColor(.appMuted)
        .frame(height: 38, alignment: .top)
      Button(action: action) {
        HStack(spacing: 6) {
          Text("Open")
          Image(systemName: "arrow.right")
        }
        .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
        .padding(.horizontal, 22).frame(height: 42)
        .background(AppTheme.mainGradient).clipShape(Capsule())
      }
      .buttonStyle(.plain)
    }
    .padding(20).frame(maxWidth: .infinity, alignment: .leading).appCard()
  }
}
