import SwiftUI

struct CoinLiveScanView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var vm: CoinScannerViewModel
  @EnvironmentObject var historyVM: HistoryViewModel
  @State private var showCollection = false

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        BackButton("Back to Tools") { state.menu = .tools }
        TabHeader(
          icon: "viewfinder", title: "Coin Scanner",
          subtitle: "Scan your coin and discover its value.", assetName: "CoinIcon")
        Spacer()
        HStack(spacing: 8) {
          Circle().fill(Color.green).frame(width: 10, height: 10)
          Text("Camera Scan").font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
        }
        .padding(.horizontal, 20).frame(height: 44)
        .background(AppTheme.mainGradient).clipShape(Capsule())
        Button("Collection") { showCollection = true }
          .buttonStyle(.plain).foregroundColor(.appPurple)
      }
      HStack(alignment: .top, spacing: 20) {
        ZStack {
          RoundedRectangle(cornerRadius: 28, style: .continuous).fill(Color.black)
          // Preserve photo
          if let image = (vm.step == .back ? vm.backImage : vm.frontImage) ?? vm.frontImage {
            Image(nsImage: image).resizable().scaledToFit()
              .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
          } else {
            Text("Capture or upload the front of a coin")
              .font(.system(size: 15)).foregroundColor(.white.opacity(0.7))
          }
          ScanCorners()
          // Scan animation
          Rectangle().fill(Color.cyan).frame(height: 2)
            .offset(y: vm.isScanning ? 180 - (360 * CGFloat(vm.scanProgress)) : 0)
            .opacity(vm.isScanning ? 1 : 0.9)
          if vm.isScanning {
            VStack(spacing: 10) {
              ProgressView().tint(.white)
              Text("Scanning... \(Int(vm.scanProgress * 100))%")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
            }
          }
        }
        .frame(maxWidth: .infinity, minHeight: 420)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color.appPurple.opacity(0.25), radius: 18, y: 10)

        VStack(alignment: .leading, spacing: 14) {
          HStack(spacing: 8) {
            Text("💡").font(.system(size: 20))
            Text("How Scanning Works").font(.system(size: 18, weight: .bold)).foregroundColor(
              .appInk)
          }
          HowRow(number: 1, icon: "camera.fill", text: "Point the camera at the coin.")
          HowRow(number: 2, icon: "viewfinder", text: "Keep the coin inside the frame.")
          HowRow(number: 3, icon: "chart.bar.fill", text: "AI reads the coin and shows its value.")
          Divider()
          HStack(spacing: 8) {
            Image(systemName: "info.circle.fill").foregroundColor(.appPurple)
            Text("Tip").font(.system(size: 15, weight: .bold)).foregroundColor(.appInk)
          }
          Text("Use good light. Hold the coin steady. Scan both sides for the best result.")
            .font(.system(size: 14)).foregroundColor(.appMuted)
          Spacer()
          // Direct scan
          Button {
            if vm.frontDone && !vm.isScanning {
              vm.identify()
            } else {
              vm.capturePhoto(forFront: true)
            }
          } label: {
            Image(systemName: vm.frontDone ? "magnifyingglass" : "camera.fill").font(
              .system(size: 28)
            ).foregroundColor(.white)
              .frame(width: 84, height: 84).background(AppTheme.mainGradient).clipShape(Circle())
              .shadow(color: Color.appPurple.opacity(0.35), radius: 14, y: 6)
          }
          .buttonStyle(.plain)
          .frame(maxWidth: .infinity)
          Text(vm.frontDone ? "Tap the button to scan" : "Tap the button to capture").font(
            .system(size: 13)
          ).foregroundColor(.appMuted)
            .frame(maxWidth: .infinity)
        }
        .padding(24).frame(width: 340).appCard()
      }
      if let error = vm.errorMessage {
        HStack(alignment: .top, spacing: 10) {
          Image(systemName: "exclamationmark.circle.fill")
          Text(error)
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundColor(.orange)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
      }
      // Front scan
      if vm.frontDone && !vm.isScanning && vm.errorMessage == nil {
        Text(
          vm.backDone
            ? "Front and back ready. Scan to identify the coin."
            : "Front ready. You can scan now or add the optional back photo."
        )
        .font(.system(size: 14, weight: .medium)).foregroundColor(.appGreen)
      }
      HStack(spacing: 16) {
        Button {
          vm.pickPhoto(forFront: true)
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "arrow.clockwise")
            Text("1 FRONT • \(vm.frontDone ? "DONE" : "TAP")")
          }
          .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
          .frame(maxWidth: .infinity, minHeight: 52).background(AppTheme.mainGradient)
          .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        // Optional back
        Button {
          vm.capturePhoto(forFront: false)
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "arrow.uturn.left")
            Text("2 BACK • \(vm.backDone ? "DONE" : "OPTIONAL")")
          }
          .font(.system(size: 14, weight: .semibold)).foregroundColor(.appPurple)
          .frame(maxWidth: .infinity, minHeight: 52).background(Color.appPurpleSoft)
          .clipShape(Capsule())
        }
        .buttonStyle(.plain).disabled(vm.isScanning)
        // Direct scan
        Button {
          if vm.frontDone { vm.identify() }
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
            Text(vm.isScanning ? "SCANNING..." : "SCAN COIN")
          }
          .font(.system(size: 14, weight: .semibold)).foregroundColor(.appInk)
          .frame(maxWidth: .infinity, minHeight: 52).background(
            vm.frontDone ? Color.appSurface : Color.gray.opacity(0.3)
          )
          .clipShape(Capsule()).shadow(color: Color.appPurple.opacity(0.1), radius: 8, y: 4)
        }
        .buttonStyle(.plain).disabled(!vm.frontDone || vm.isScanning)
        Button {
          vm.capturePhoto(forFront: !vm.frontDone)
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "photo")
            Text("Take photo")
          }
          .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
          .padding(.horizontal, 24).frame(height: 52).background(Color.appInk).clipShape(Capsule())
        }
        .buttonStyle(.plain)
        Button {
          vm.pickPhoto(forFront: !vm.frontDone)
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "icloud.and.arrow.up")
            Text("Upload photo")
          }
          .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
          .padding(.horizontal, 24).frame(height: 52).background(AppTheme.mainGradient).clipShape(
            Capsule())
        }
        .buttonStyle(.plain)
      }
    }
    .padding(.horizontal, 40).padding(.top, 36).padding(.bottom, 24)
    .sheet(isPresented: $vm.showCamera) {
      CameraCaptureView { vm.useCapturedPhoto($0) }
    }
    .sheet(isPresented: $showCollection) {
      CoinCollectionView()
    }
  }
}
