import SwiftUI

struct SavedCoinsView: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  let navigate: (Route) -> Void
  @State private var pendingDeletion: CoinResult?
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Saved Coins", back: { dismiss() })
      ScrollView {
        LazyVStack(spacing: 12) {
          if store.savedCoins.isEmpty {
            EmptyState(
              icon: "CoinIcon", title: "No saved coins",
              detail: "Scan a coin and choose Save to Collection to keep its details.")
          }
          ForEach(Array(store.savedCoins.enumerated()), id: \.offset) { _, coin in
            Button {
              store.openSavedCoin(coin)
              navigate(.coinDetails)
            } label: {
              HStack(spacing: 12) {
                AssetIcon(name: "CoinIcon", size: 30)
                VStack(alignment: .leading, spacing: 5) {
                  Text(coin.name).font(.headline)
                  Text("\(coin.country) • \(coin.year)").font(.caption).foregroundStyle(Brand.muted)
                }
                Spacer()
                Image(systemName: "chevron.right")
              }.foregroundStyle(Brand.text).padding(18).background(
                .white, in: RoundedRectangle(cornerRadius: 20))
            }.buttonStyle(.plain)
              .contextMenu { Button("Delete", role: .destructive) { pendingDeletion = coin } }
          }
        }.padding(20).frame(maxWidth: 900).frame(maxWidth: .infinity)
      }
    }.background(Brand.background)
      .confirmationDialog(
        "Delete this saved coin?",
        isPresented: Binding(
          get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } })
      ) {
        Button("Delete", role: .destructive) {
          if let coin = pendingDeletion { store.removeSavedCoin(coin) }
          pendingDeletion = nil
        }
      }
  }
}
