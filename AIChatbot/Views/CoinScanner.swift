import PhotosUI
import SwiftUI
import UIKit

struct CoinScanner: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
  let navigate: (Route) -> Void
  @State private var selectedPhoto: PhotosPickerItem?
  @State private var cameraImage: UIImage?
  @State private var frontImage: UIImage?
  @State private var backImage: UIImage?
  @State private var showCamera = false
  @State private var side = 0
  @State private var clearDraftOnDisappear = false
  var body: some View {
    GeometryReader { proxy in
      VStack(spacing: 0) {
        PageHeader(title: "Coin Scanner")
        ScrollView {
          VStack(alignment: .leading, spacing: isPad ? 24 : 18) {
            HStack {
              AssetIcon(name: "CoinIcon", size: isPad ? 38 : 30)
              VStack(alignment: .leading) {
                Text("AI Coin Valuer").font(isPad ? .system(size: 20, weight: .bold) : .headline)
                Text("Scan your coin and discover its details")
                  .font(isPad ? .system(size: 15) : .caption).foregroundStyle(Brand.muted)
              }
              .layoutPriority(1)
              Spacer()
              Text("LIVE SCAN").font(isPad ? .footnote.bold() : .caption2.bold()).foregroundStyle(
                Brand.purple)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ZStack {
              RoundedRectangle(cornerRadius: 24).fill(Color(red: 0.13, green: 0.14, blue: 0.22))
              if let image = side == 0 ? frontImage : backImage {
                Image(uiImage: image).resizable().scaledToFit()
                  .frame(maxWidth: .infinity).frame(height: isPad ? 500 : 260)
                  .clipShape(RoundedRectangle(cornerRadius: 24))
              } else {
                Image("CoinScannerPhoto").resizable().scaledToFit()
                  .frame(maxWidth: .infinity).frame(height: isPad ? 500 : 260)
                  .clipShape(RoundedRectangle(cornerRadius: 24)).opacity(0.7)
              }
              Circle().stroke(.white, style: StrokeStyle(lineWidth: isPad ? 2.5 : 2, dash: [7]))
                .frame(width: isPad ? 270 : 225, height: isPad ? 270 : 225)
              VStack {
                Spacer()
                Text(
                  (side == 0 ? frontImage : backImage) == nil
                    ? "Upload or capture the \(side == 0 ? "front" : "back") photo"
                    : "Align coin in circular guide"
                )
                .font(isPad ? .subheadline.bold() : .caption.bold()).foregroundStyle(.white)
                .padding(.horizontal, isPad ? 14 : 9).padding(.vertical, isPad ? 11 : 9)
                .background(.black.opacity(0.5), in: Capsule()).padding(.bottom, 17)
              }
            }
            .frame(maxWidth: .infinity).frame(height: isPad ? 500 : 260)
            .background(
              Color(red: 0.13, green: 0.14, blue: 0.22), in: RoundedRectangle(cornerRadius: 24))
            HStack(spacing: isPad ? 16 : 12) {
              ForEach(0..<2) { index in
                Button {
                  side = index
                } label: {
                  Text(index == 0 ? "1 Front" : "2 Back")
                    .font(isPad ? .system(size: 17, weight: .bold) : .subheadline.bold())
                    .frame(maxWidth: .infinity).padding(isPad ? 16 : 12)
                    .foregroundStyle(side == index ? .white : Brand.purple)
                    .background(side == index ? Brand.purple : Brand.lavender, in: Capsule())
                }
              }
            }
            photoActions
            Button {
              navigate(.coinCollection)
            } label: {
              Label("Saved Collection (\(store.savedCoins.count))", systemImage: "tray.full")
                .frame(maxWidth: .infinity).padding(isPad ? 16 : 12)
            }.buttonStyle(.bordered)
            if let image = frontImage ?? backImage ?? cameraImage {
              PrimaryButton(
                title: store.isBusy ? "Scanning..." : "Identify coin", icon: "CoinIcon",
                height: isPad ? 68 : 55, fontSize: isPad ? 19 : 16
              ) {
                let selectedSide = frontImage == nil ? "back" : "front"
                let selectedImage = frontImage ?? backImage ?? image
                Task {
                  await store.scanCoin(
                    selectedImage, back: selectedSide == "front" ? backImage : nil,
                    imageSide: selectedSide)
                  if store.coin != nil && store.coinScanError == nil {
                    clearDraftOnDisappear = true
                    navigate(.coinDetails)
                  }
                }
              }.disabled(store.isBusy)
            }
            if let error = store.coinScanError {
              HStack(alignment: .top, spacing: 10) {
                Label(error, systemImage: "exclamationmark.circle.fill")
                  .frame(maxWidth: .infinity, alignment: .leading)
                if let image = frontImage ?? backImage ?? cameraImage {
                  Button("Retry") {
                    let selectedSide = frontImage == nil ? "back" : "front"
                    Task {
                      await store.scanCoin(
                        frontImage ?? backImage ?? image,
                        back: selectedSide == "front" ? backImage : nil,
                        imageSide: selectedSide)
                      if store.coin != nil && store.coinScanError == nil {
                        clearDraftOnDisappear = true
                        navigate(.coinDetails)
                      }
                    }
                  }.disabled(store.isBusy)
                }
              }
              .font(.caption).foregroundStyle(.orange).padding(12)
              .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            }
            Card {
              VStack(alignment: .leading, spacing: 12) {
                Text("How Scanning Works")
                  .font(isPad ? .system(size: 19, weight: .bold) : .headline).foregroundStyle(
                    Brand.text)
                Text(
                  "1  Point the camera straight at the coin.\n2  Keep the coin centered in the guide.\n3  Scan both sides for a clearer identification."
                )
                .font(isPad ? .system(size: 16) : .subheadline).foregroundStyle(Brand.muted)
                .lineSpacing(isPad ? 10 : 7)
                Text("Estimates are informational; confirm market value with current listings.")
                  .font(isPad ? .footnote : .caption).foregroundStyle(Brand.muted)
              }
            }
            if let coin = store.coin {
              Button {
                navigate(.coinDetails)
              } label: {
                HStack {
                  AssetIcon(name: "CoinIcon")
                  Text("Last scanned: \(coin.name)")
                  Spacer()
                  Image(systemName: "chevron.right")
                }
                .foregroundStyle(Brand.text).padding(16).background(
                  .white, in: RoundedRectangle(cornerRadius: 16))
              }
            }
          }.padding(horizontalSizeClass == .regular ? 32 : 20)
            .frame(maxWidth: isPad ? 1080 : .infinity)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
      }
      .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
    }
    .clipped()
    .sheet(isPresented: $showCamera) { CameraPicker(image: $cameraImage) }
    .onChange(of: selectedPhoto) { _, item in
      let selectedSide = side
      Task {
        guard let data = try? await item?.loadTransferable(type: Data.self),
          let image = UIImage(data: data)
        else { return }
        if selectedSide == 0 { frontImage = image } else { backImage = image }
      }
    }
    .onChange(of: cameraImage) { _, image in
      if let image { if side == 0 { frontImage = image } else { backImage = image } }
    }
    .onDisappear {
      guard clearDraftOnDisappear else { return }
      frontImage = nil
      backImage = nil
      cameraImage = nil
      selectedPhoto = nil
      side = 0
      clearDraftOnDisappear = false
    }
  }
  private var photoActions: some View {
    (dynamicTypeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))) {
        Button {
          if UIImagePickerController.isSourceTypeAvailable(.camera) {
            showCamera = true
          } else {
            store.errorMessage = "Camera is unavailable on this device."
          }
        } label: {
          photoActionLabel(
            "Capture coin", icon: "camera.fill", foreground: .white, background: Brand.purple)
        }
        .buttonStyle(.plain)
        PhotosPicker(selection: $selectedPhoto, matching: .images) {
          photoActionLabel(
            "Upload", icon: "photo", foreground: Brand.purple, background: Brand.lavender)
        }
        .buttonStyle(.plain)
      }
  }
  private func photoActionLabel(_ title: String, icon: String, foreground: Color, background: Color)
    -> some View
  {
    HStack(spacing: 6) {
      Image(systemName: icon)
      Text(title).lineLimit(1).minimumScaleFactor(0.85)
    }
    .font(isPad ? .system(size: 17, weight: .semibold) : .subheadline.weight(.semibold))
    .foregroundStyle(foreground)
    .frame(maxWidth: .infinity, minHeight: isPad ? 66 : 54)
    .background(background, in: Capsule())
  }
}
