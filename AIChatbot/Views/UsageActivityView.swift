import SwiftUI

struct UsageActivityView: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Usage & Activity", back: { dismiss() })
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          Text("Your activity at a glance")
            .font(.subheadline).foregroundStyle(Brand.muted)
          LazyVGrid(columns: columns, spacing: 14) {
            metric("Total Chats", store.threads.count.formatted(), "ChatIcon")
            metric("AI Tokens", store.tokensUsed.formatted(), "CoinIcon")
            metric("Tools Run", store.usageCount.formatted(), "ToolsIcon")
            metric("AI Status", store.aiStatus, "AiIcon")
          }
        }
        .padding(20)
        .frame(maxWidth: 900, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .top)
      }
    }
    .background(Brand.background)
  }

  private func metric(_ title: String, _ value: String, _ icon: String) -> some View {
    Card {
      VStack(alignment: .leading, spacing: 12) {
        HStack(spacing: 8) {
          AssetIcon(name: icon, size: 22)
          Text(title.uppercased())
            .font(.system(size: 12, weight: .semibold)).foregroundStyle(Brand.muted)
        }
        Text(value)
          .font(.system(size: 28, weight: .bold)).lineLimit(1).minimumScaleFactor(0.65)
          .foregroundStyle(Brand.text)
      }
      .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
    }
  }
}
