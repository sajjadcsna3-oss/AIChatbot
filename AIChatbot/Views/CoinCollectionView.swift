import SwiftUI

struct CoinCollectionView: View {
  @EnvironmentObject var historyVM: HistoryViewModel
  @State private var selected: SavedChat?

  private var coins: [SavedChat] { historyVM.savedChats.filter { $0.coin != nil } }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Coin Collection").font(.system(size: 24, weight: .bold)).foregroundColor(.appInk)
      if coins.isEmpty {
        Text("No saved coins yet. Scan a coin and choose Save to Collection.")
          .foregroundColor(.appMuted)
      } else {
        ScrollView {
          ForEach(coins) { entry in
            Button {
              selected = entry
            } label: {
              HStack {
                Image(systemName: "circle.stack.fill").foregroundColor(.orange)
                VStack(alignment: .leading, spacing: 4) {
                  Text(entry.title).font(.system(size: 17, weight: .semibold))
                  Text(entry.detail).font(.system(size: 13)).foregroundColor(.appMuted).lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
              }
              .foregroundColor(.appInk).padding().appCard()
            }
            .buttonStyle(.plain)
          }
        }
      }
    }
    .padding(28).frame(minWidth: 540, minHeight: 360)
    .sheet(item: $selected) { entry in
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text(entry.title).font(.system(size: 24, weight: .bold))
          if let coin = entry.coin {
            DetailRow(icon: "globe", label: "Country", value: coin.country)
            DetailRow(icon: "calendar", label: "Year", value: coin.year)
            DetailRow(icon: "circle.stack", label: "Metal", value: coin.metal)
            DetailRow(icon: "scalemass", label: "Weight", value: coin.weight)
            DetailRow(icon: "circle.dashed", label: "Diameter", value: coin.diameter)
            DetailRow(icon: "diamond", label: "Face value", value: coin.value)
            Text(coin.about).textSelection(.enabled)
          }
        }.padding(28)
      }.frame(minWidth: 550, minHeight: 440)
    }
  }
}
