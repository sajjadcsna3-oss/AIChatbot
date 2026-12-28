import SwiftUI

struct CoinResultView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var vm: CoinScannerViewModel
  @EnvironmentObject var historyVM: HistoryViewModel
  let result: CoinResult
  @State private var showingBack = false

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        BackButton("Back to Tools") { state.menu = .tools }
        TabHeader(
          icon: "viewfinder", title: "Coin Scanner • Result",
          subtitle: "Here are the details of your coin.", assetName: "CoinIcon")
        Spacer()
      }
      HStack(alignment: .top, spacing: 24) {
        VStack(spacing: 18) {
          ZStack {
            Circle().fill(Color.appPurpleSoft).frame(width: 260, height: 260)
            if let image = showingBack ? vm.backImage : vm.frontImage {
              Image(nsImage: image).resizable().scaledToFit()
                .frame(width: 220, height: 220).clipShape(Circle())
            } else {
              Circle().fill(Color.gray.opacity(0.2)).frame(width: 220, height: 220)
              Text("\(result.denomination)\n\(result.year)").font(.system(size: 28, weight: .bold))
                .foregroundColor(.appInk).multilineTextAlignment(.center)
            }
          }
          HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
            Text(result.confidenceText)
          }
          .font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
          .padding(.horizontal, 24).frame(height: 48)
          .background(AppTheme.mainGradient).clipShape(Capsule())
          HStack(spacing: 0) {
            FrontBackPill(title: "Front", selected: !showingBack) { showingBack = false }
            if vm.backImage != nil {
              FrontBackPill(title: "Back", selected: showingBack) { showingBack = true }
            }
          }
          .background(Color.appPurpleSoft).clipShape(Capsule())
        }
        .frame(width: 300)

        VStack(alignment: .leading, spacing: 0) {
          HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
              Text(result.title).font(.system(size: 26, weight: .bold)).foregroundColor(.appInk)
              Text("Identified from your photo").font(.system(size: 14)).foregroundColor(.appMuted)
            }
          }
          .padding(20)
          ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
              DetailRow(icon: "globe", label: "Country", value: result.country)
              DetailRow(icon: "calendar", label: "Year", value: result.year)
              DetailRow(icon: "calendar.badge.plus", label: "Issued", value: result.issued)
              DetailRow(
                icon: "arrow.triangle.2.circlepath", label: "In circulation",
                value: result.inCirculation)
              DetailRow(icon: "circle.stack", label: "Metal", value: result.metal)
              DetailRow(icon: "list.bullet", label: "Composition", value: result.composition)
              DetailRow(icon: "scalemass", label: "Weight", value: result.weight)
              DetailRow(icon: "circle.dashed", label: "Diameter", value: result.diameter)
              DetailRow(icon: "circle", label: "Shape", value: result.shape)
              DetailRow(icon: "circle.lefthalf.filled", label: "Edge", value: result.edge)
              DetailRow(icon: "diamond", label: "Value", value: result.value)
              DetailRow(icon: "building.columns", label: "Mint", value: result.mint)
              DetailRow(icon: "photo", label: "Front (obverse)", value: result.obverse)
              DetailRow(icon: "photo.fill", label: "Back (reverse)", value: result.reverse)
              if !result.about.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                  Text("About this coin").font(.system(size: 15, weight: .bold)).foregroundColor(
                    .appInk)
                  Text(result.about).font(.system(size: 14)).foregroundColor(.appMuted)
                }
                .padding(20)
              }
            }
          }
          .frame(maxHeight: 380)
          HStack(spacing: 12) {
            Image(systemName: "shield.checkmark.fill").foregroundColor(.appGreen).font(
              .system(size: 28))
            VStack(alignment: .leading, spacing: 2) {
              Text("Confidence").font(.system(size: 15, weight: .bold)).foregroundColor(.appInk)
              Text("\(Int(result.confidence * 100))% • AI confidence estimate").font(
                .system(size: 13)
              ).foregroundColor(.appMuted)
            }
            GeometryReader { geo in
              ZStack(alignment: .leading) {
                Capsule().fill(Color.appPurpleSoft)
                Capsule().fill(AppTheme.mainGradient).frame(
                  width: geo.size.width * result.confidence)
              }
            }
            .frame(height: 10)
          }
          .padding(20)
          HStack(spacing: 16) {
            Button {
              historyVM.save(
                id: result.id, title: result.title, source: "Coin Scanner",
                detail: "\(result.year) • \(result.metal) • \(result.value)\n\(result.about)",
                coin: result)
            } label: {
              HStack(spacing: 8) {
                Image(systemName: "arrow.down")
                Text("Save to Collection")
              }
              .font(.system(size: 15, weight: .semibold)).foregroundColor(.appPurple)
              .frame(maxWidth: .infinity, minHeight: 52)
              .overlay(Capsule().stroke(Color.appPurple.opacity(0.3), lineWidth: 1))
            }
            .buttonStyle(.plain)
            Button {
              vm.scanAnother()
            } label: {
              HStack(spacing: 8) {
                Image(systemName: "arrow.clockwise")
                Text("Scan Another Coin")
              }
              .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
              .frame(maxWidth: .infinity, minHeight: 52).background(AppTheme.mainGradient)
              .clipShape(Capsule())
            }
            .buttonStyle(.plain)
          }
          .padding(20)
        }
        .appCard()
      }
      Spacer()
    }
    .padding(.horizontal, 40).padding(.top, 36).padding(.bottom, 24)
  }
}
