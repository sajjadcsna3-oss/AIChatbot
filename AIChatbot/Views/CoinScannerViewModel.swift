import AppKit
import Combine
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class CoinScannerViewModel: ObservableObject {
  enum CoinStep { case front, back, result }

  @Published var step: CoinStep = .front
  @Published var frontImage: NSImage?
  @Published var backImage: NSImage?
  @Published var isScanning = false
  @Published var scanProgress: Double = 0
  @Published var result: CoinResult?
  @Published var errorMessage: String?
  @Published var showCamera = false
  private var cameraForFront = true
  private let appState: AppState

  init(appState: AppState) { self.appState = appState }

  var frontDone: Bool { frontImage != nil }
  var backDone: Bool { backImage != nil }

  func pickPhoto(forFront: Bool) {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.png, .jpeg]
    panel.allowsMultipleSelection = false
    panel.message = forFront ? "Choose the FRONT of the coin" : "Choose the BACK of the coin"
    panel.begin { [weak self] response in
      guard let self, response == .OK, let url = panel.url,
        let image = NSImage(contentsOf: url)
      else { return }
      Task { @MainActor in
        if forFront { self.frontImage = image } else { self.backImage = image }
        self.step = forFront ? .front : .back
        self.errorMessage = nil
      }
    }
  }

  func capturePhoto(forFront: Bool) {
    cameraForFront = forFront
    showCamera = true
  }

  func useCapturedPhoto(_ image: NSImage) {
    if cameraForFront {
      frontImage = image
      step = .front
    } else {
      backImage = image
      step = .back
    }
    errorMessage = nil
  }

  func goToBack() {
    guard frontDone else {
      errorMessage = "First scan the front of the coin."
      return
    }
    step = .back
  }

  func identify() {
    guard frontDone, let front = frontImage else {
      errorMessage = "First scan the front of the coin."
      return
    }
    isScanning = true
    scanProgress = 0
    errorMessage = nil
    Task {
      // Scan progress
      let progressTask = Task {
        for i in 1...90 {
          try? await Task.sleep(nanoseconds: 200_000_000)
          if Task.isCancelled { break }
          scanProgress = min(0.9, Double(i) / 100)
        }
      }
      do {
        let res = try await CoinScannerService.identify(front: front, back: backImage)
        progressTask.cancel()
        result = res
        appState.toolsRun += 1
        scanProgress = 1
        isScanning = false
        step = .result
      } catch {
        progressTask.cancel()
        errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        isScanning = false
        scanProgress = 0
      }
    }
  }

  func scanAnother() {
    frontImage = nil
    backImage = nil
    result = nil
    scanProgress = 0
    errorMessage = nil
    step = .front
  }
}
