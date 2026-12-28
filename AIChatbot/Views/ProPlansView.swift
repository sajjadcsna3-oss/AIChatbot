import SwiftUI

struct ProPlansView: View {
  @EnvironmentObject var state: AppState

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 12) {
        Image(systemName: "crown.fill")
          .font(.system(size: 24)).foregroundColor(.appPurple)
        VStack(alignment: .leading, spacing: 4) {
          Text("Plans and billing")
            .font(.system(size: 22, weight: .bold)).foregroundColor(.appInk)
          Text("Subscription products have not been configured for this app.")
            .font(.system(size: 14)).foregroundColor(.appMuted)
        }
      }
      Text(
        "The free app currently includes chat, coin scanning, PDF tools, and saved history. Purchases will appear here when App Store products are available."
      )
      .font(.system(size: 14)).foregroundColor(.appInk)
      Divider()
      Text("API requests from this Mac: \(state.apiCalls)")
        .font(.system(size: 14)).foregroundColor(.appMuted)
    }
    .padding(24).frame(maxWidth: .infinity, alignment: .leading).appCard()
  }
}
