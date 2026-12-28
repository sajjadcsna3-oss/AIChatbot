import AVFoundation
import AppKit
import Combine
import SwiftUI

final class CameraController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
  let session = AVCaptureSession()
  private let output = AVCapturePhotoOutput()
  private var completion: ((NSImage) -> Void)?
  @Published var isReady = false
  @Published var errorMessage: String?

  func start() {
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized: configure()
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { [weak self] allowed in
        DispatchQueue.main.async {
          if allowed {
            self?.configure()
          } else {
            self?.errorMessage = "Camera access was denied. You can still upload a photo."
          }
        }
      }
    default:
      errorMessage = "Camera access is off. Enable it in System Settings or upload a photo."
    }
  }

  private func configure() {
    guard let device = AVCaptureDevice.default(for: .video) else {
      errorMessage = "No camera is connected. Upload a photo instead."
      return
    }
    do {
      session.beginConfiguration()
      session.sessionPreset = .photo
      let input = try AVCaptureDeviceInput(device: device)
      guard session.canAddInput(input), session.canAddOutput(output) else {
        session.commitConfiguration()
        errorMessage = "This camera cannot capture photos. Upload a photo instead."
        return
      }
      session.addInput(input)
      session.addOutput(output)
      session.commitConfiguration()
      DispatchQueue.global(qos: .userInitiated).async {
        self.session.startRunning()
        DispatchQueue.main.async {
          self.isReady = self.session.isRunning
          if !self.isReady { self.errorMessage = "Could not start the camera." }
        }
      }
    } catch {
      session.commitConfiguration()
      errorMessage = error.localizedDescription
    }
  }

  func capture(completion: @escaping (NSImage) -> Void) {
    self.completion = completion
    output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
  }

  func photoOutput(
    _ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto,
    error: Error?
  ) {
    DispatchQueue.main.async {
      if let error {
        self.errorMessage = error.localizedDescription
        return
      }
      guard let data = photo.fileDataRepresentation(), let image = NSImage(data: data) else {
        self.errorMessage = "Could not read the captured photo."
        return
      }
      self.completion?(image)
      self.completion = nil
    }
  }

  func stop() {
    DispatchQueue.global(qos: .userInitiated).async { self.session.stopRunning() }
  }
}

private struct CameraPreview: NSViewRepresentable {
  let session: AVCaptureSession

  private final class PreviewView: NSView {
    override func layout() {
      super.layout()
      layer?.frame = bounds
    }
  }

  func makeNSView(context: Context) -> NSView {
    let view = PreviewView()
    view.wantsLayer = true
    let preview = AVCaptureVideoPreviewLayer(session: session)
    preview.videoGravity = .resizeAspectFill
    view.layer = preview
    return view
  }

  func updateNSView(_ view: NSView, context: Context) {
    view.layer?.frame = view.bounds
  }
}

struct CameraCaptureView: View {
  @Environment(\.dismiss) private var dismiss
  @StateObject private var camera = CameraController()
  let onCapture: (NSImage) -> Void

  var body: some View {
    VStack(spacing: 16) {
      HStack {
        Text("Capture Coin").font(.system(size: 24, weight: .bold))
        Spacer()
        Button("Cancel") { dismiss() }
      }
      CameraPreview(session: camera.session)
        .frame(minWidth: 640, minHeight: 420)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(ScanCorners().padding(36))
      if let error = camera.errorMessage { Text(error).foregroundColor(.red) }
      Button {
        camera.capture { image in
          onCapture(image)
          dismiss()
        }
      } label: {
        Label("Capture Photo", systemImage: "camera.fill")
          .font(.system(size: 16, weight: .semibold))
          .foregroundColor(.white).padding(.horizontal, 28).frame(height: 50)
          .background(AppTheme.mainGradient).clipShape(Capsule())
      }
      .buttonStyle(.plain).disabled(!camera.isReady)
    }
    .padding(24)
    .onAppear { camera.start() }
    .onDisappear { camera.stop() }
  }
}
