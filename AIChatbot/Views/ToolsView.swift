import SwiftUI

struct ToolsView: View {
  @EnvironmentObject var state: AppState

  var body: some View {
    GeometryReader { geometry in
      ScrollView {
        VStack(alignment: .leading, spacing: 20) {
          TabHeader(
            icon: "sparkles", title: "Tools",
            subtitle: "Choose a tool to get started — all powered by AI.", assetName: "ToolsIcon")
          LazyVGrid(
            columns: Array(
              repeating: GridItem(.flexible(), spacing: 18),
              count: geometry.size.width >= 1100 ? 4 : 3), spacing: 18
          ) {
            ForEach(ToolKind.allCases.filter(isEnabled)) { tool in
              ToolCard(tool: tool) {
                switch tool {
                case .coinScanner: state.menu = .coinScanner
                case .pdfScanner: state.menu = .pdfScanner
                default: state.activeTool = tool
                }
              }
            }
          }
        }
        .padding(.horizontal, 40).padding(.top, 36).padding(.bottom, 24)
      }
    }
    .sheet(item: $state.activeTool) { tool in
      ToolDetailView(tool: tool)
        .frame(minWidth: 640, minHeight: 480)
    }
  }

  private func isEnabled(_ tool: ToolKind) -> Bool {
    state.isToolEnabled(tool)
  }
}
