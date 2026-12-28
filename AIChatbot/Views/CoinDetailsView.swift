import SwiftUI
import UIKit

struct CoinDetailsView: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @State private var side = 0
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Coin Details", back: { dismiss() })
      ScrollView {
        if let coin = store.coin {
          VStack(alignment: .leading, spacing: 18) {
            Text("Result Found").font(.title3.bold()).foregroundStyle(Brand.text)
            Text("Details inferred from your scanned photo").font(.subheadline).foregroundStyle(
              Brand.muted)
            Group {
              if let image = (side == 0 ? store.coinImage : store.coinBackImage) {
                Image(uiImage: image).resizable().scaledToFit()
              } else {
                VStack(spacing: 10) {
                  Image(systemName: "sparkles").font(.system(size: 38))
                  Text("No photo of this side").font(.caption.bold())
                  Text(side == 0 ? coin.obverse : coin.reverse)
                    .font(.caption).multilineTextAlignment(.center).lineLimit(5)
                }
                .foregroundStyle(Brand.purple).frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Brand.lavender)
              }
            }.frame(
              width: horizontalSizeClass == .regular ? 320 : 245,
              height: horizontalSizeClass == .regular ? 320 : 245
            )
            .clipShape(Circle()).frame(maxWidth: .infinity).shadow(
              color: Brand.purple.opacity(0.2), radius: 20)
            Text(coin.confidence).font(.caption.bold()).foregroundStyle(.white).padding(9)
              .background(Brand.purple, in: Capsule()).frame(maxWidth: .infinity)
            HStack {
              Button(store.coinImage != nil ? "Front" : "Front • Description") { side = 0 }
              Spacer()
              Button(store.coinBackImage != nil ? "Back" : "Back • Description") { side = 1 }
            }.padding(.horizontal, 60).foregroundStyle(Brand.purple)
            Card {
              VStack(alignment: .leading, spacing: 18) {
                Text(coin.name).font(.title3.bold()).foregroundStyle(Brand.text)
                Text(
                  store.coinScanNotice == nil
                    ? "Identified from your photo" : "Captured from your photo"
                )
                .font(.caption).foregroundStyle(Brand.muted)
                detail("Country", coin.country, "globe")
                detail("Year", coin.year, "calendar")
                detail("Issued", coin.issued, "calendar.badge.plus")
                detail("In circulation", coin.inCirculation, "arrow.triangle.2.circlepath")
                detail("Metal", coin.metal, "cube")
                detail("Denomination", coin.denomination, "banknote")
                detail("Composition", coin.composition, "circle.hexagongrid")
                detail("Shape", coin.shape, "circle")
                detail("Edge", coin.edge, "circle.dashed")
                detail("Mint", coin.mint, "building.2")
                detail("Weight", coin.weight, "scalemass")
                detail("Diameter", coin.diameter, "ruler")
                detail("Estimated Value", coin.estimatedValue, "diamond")
                detail("Front / obverse", coin.obverse, "photo")
                detail("Back / reverse", coin.reverse, "photo.fill")
                Text(
                  store.coinScanNotice == nil
                    ? "AI estimate • \(coin.confidence)" : "Local OCR • \(coin.confidence)"
                )
                .font(.caption).foregroundStyle(Brand.purple)
              }
            }
            if let notice = store.coinScanNotice {
              Label(notice, systemImage: "info.circle.fill")
                .font(.caption)
                .foregroundStyle(.orange)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            }
            Card {
              VStack(alignment: .leading, spacing: 8) {
                Text(store.coinScanNotice == nil ? "Did you know?" : "Scan note").font(.headline)
                Text(coin.about.isEmpty ? coin.notes : coin.about).font(.subheadline)
                  .foregroundStyle(Brand.muted)
              }
            }
            PrimaryButton(
              title: store.savedCoins.contains(coin) ? "Saved to Collection" : "Save to Collection",
              icon: "ExportIcon"
            ) { store.saveCoin() }
            .disabled(store.savedCoins.contains(coin))
            SecondaryButton(
              title: store.showingSavedCoin ? "Back to Collection" : "Scan Another Coin"
            ) { dismiss() }
          }.padding(horizontalSizeClass == .regular ? 32 : 20)
            .frame(maxWidth: horizontalSizeClass == .regular ? 820 : .infinity)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        } else {
          EmptyState(
            icon: "CoinIcon", title: "No coin scanned", detail: "Scan or upload a coin image first."
          ).padding(20)
        }
      }
    }.background(Brand.background)
      .onAppear { side = store.coinImage == nil && store.coinBackImage != nil ? 1 : 0 }
  }
  private func detail(_ label: String, _ value: String, _ icon: String) -> some View {
    HStack {
      Image(systemName: icon).foregroundStyle(Brand.purple).frame(width: 25)
      Text(label).foregroundStyle(Brand.muted)
      Spacer()
      Text(value).foregroundStyle(Brand.text)
    }.font(.subheadline)
  }
}
