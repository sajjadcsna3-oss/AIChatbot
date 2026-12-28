import SwiftUI

struct ToolsHub: View {
  let navigate: (Route) -> Void
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @AppStorage("lumina.enabledTools") private var enabledTools = "__all__"
  @AppStorage("lumina.voiceEnabled") private var voiceEnabled = true
  private var columnCount: Int {
    if horizontalSizeClass == .regular && !dynamicTypeSize.isAccessibilitySize { return 3 }
    return 2
  }
  private var visibleTools: [ToolKind] {
    let selected = Set(enabledTools.components(separatedBy: "|"))
    return ToolKind.allCases.filter { kind in
      (enabledTools == "__all__" || selected.contains(kind.rawValue))
        && (kind != .voice || voiceEnabled)
    }
  }
  var body: some View {
    GeometryReader { geometry in
      let compactCards =
        horizontalSizeClass == .regular && geometry.size.width / CGFloat(columnCount) < 135
      VStack(spacing: 0) {
        PageHeader(title: "Tools")
        ScrollView {
          VStack(alignment: .leading, spacing: 20) {
            Text("Choose a tool to get started — all powered by AI.").foregroundStyle(Brand.muted)
            LazyVGrid(
              columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: columnCount),
              spacing: 10
            ) {
              ForEach(visibleTools) { kind in
                Button {
                  navigate(.tool(kind))
                } label: {
                  VStack(alignment: .leading, spacing: compactCards ? 7 : 12) {
                    AssetIcon(name: kind.icon, size: compactCards ? 24 : 38)
                      .frame(
                        width: compactCards ? 30 : 48, height: compactCards ? 30 : 48,
                        alignment: .leading)
                    Text(kind.rawValue)
                      .font(compactCards ? .caption.weight(.semibold) : .headline)
                      .foregroundStyle(Brand.text)
                      .lineLimit(2)
                      .frame(
                        maxWidth: .infinity, minHeight: compactCards ? 28 : nil,
                        alignment: .topLeading)
                    Text(kind.subtitle)
                      .font(compactCards ? .caption2 : .subheadline)
                      .foregroundStyle(Brand.muted)
                      .multilineTextAlignment(.leading)
                      .lineLimit(compactCards ? 3 : nil)
                      .frame(
                        maxWidth: .infinity, minHeight: compactCards ? 32 : nil,
                        alignment: .topLeading)
                    HStack {
                      Text("Open").font(
                        compactCards ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                      Spacer(minLength: 2)
                      Image(systemName: "arrow.right").font(
                        compactCards ? .caption2.weight(.medium) : .subheadline.weight(.medium))
                    }.foregroundStyle(Brand.purple)
                  }
                  .frame(
                    maxWidth: .infinity,
                    minHeight: compactCards ? 124 : (horizontalSizeClass == .regular ? 205 : 170),
                    alignment: .topLeading
                  )
                  .padding(compactCards ? 10 : 16)
                  .background(.white, in: RoundedRectangle(cornerRadius: 20))
                }.buttonStyle(.plain)
              }
            }
          }
          .padding(.horizontal, horizontalSizeClass == .regular ? 16 : 20)
          .padding(.top, 20)
          .padding(.bottom, 24)
        }
      }
    }
  }
}
