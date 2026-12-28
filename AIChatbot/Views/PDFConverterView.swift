import ImageIO
import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct PDFConverterView: View {
  @EnvironmentObject private var store: AppStore
  @State private var processing = false
  @Environment(\.dismiss) private var dismiss
  @State private var photos: [PhotosPickerItem] = []
  @State private var share: ShareFile?
  @State private var importingPDF = false
  @State private var status = "Select images to create a PDF, or import a PDF to extract text."
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "PDF Converter", back: { dismiss() })
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          Text(status).foregroundStyle(Brand.muted)
          Card {
            VStack(alignment: .leading, spacing: 14) {
              Label("Images → PDF", systemImage: "photo.on.rectangle.angled").font(.headline)
              PhotosPicker(selection: $photos, maxSelectionCount: 20, matching: .images) {
                Label("Choose images", systemImage: "photo").frame(maxWidth: .infinity)
              }.buttonStyle(.borderedProminent)
              if !photos.isEmpty {
                PrimaryButton(title: "Create PDF", icon: "PdfIcon") { Task { await createPDF() } }
              }
            }
          }
          Card {
            VStack(alignment: .leading, spacing: 14) {
              Label("PDF → Text", systemImage: "doc.text").font(.headline)
              Button {
                importingPDF = true
              } label: {
                Label("Import PDF", systemImage: "doc.badge.plus").frame(maxWidth: .infinity)
              }.buttonStyle(.bordered)
            }
          }
        }.padding(20)
      }
    }.background(Brand.background)
      .disabled(processing)
      .overlay {
        if processing {
          ProgressView("Processing document…").padding().background(
            .regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
      }
      .fileImporter(isPresented: $importingPDF, allowedContentTypes: [.pdf]) { result in
        switch result {
        case .success(let url): Task { await extractPDF(url) }
        case .failure(let error): status = error.localizedDescription
        }
      }
      .sheet(item: $share) { ShareSheet(items: [$0.url]) }
  }
  private func createPDF() async {
    guard !processing else { return }
    processing = true
    defer { processing = false }
    let workDirectory = FileManager.default.temporaryDirectory.appendingPathComponent(
      "image-pdf-\(UUID().uuidString)", isDirectory: true)
    let imageDirectory = workDirectory.appendingPathComponent("images", isDirectory: true)
    do {
      try FileManager.default.createDirectory(at: imageDirectory, withIntermediateDirectories: true)
    } catch {
      status = "Could not prepare the PDF. \(error.localizedDescription)"
      return
    }
    defer { try? FileManager.default.removeItem(at: workDirectory) }
    var imageURLs: [URL] = []
    for (index, item) in photos.enumerated() {
      guard let data = try? await item.loadTransferable(type: Data.self),
        let source = CGImageSourceCreateWithData(data as CFData, nil),
        let thumbnail = CGImageSourceCreateThumbnailAtIndex(
          source, 0,
          [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: 2200,
            kCGImageSourceCreateThumbnailWithTransform: true,
          ] as CFDictionary),
        let jpeg = UIImage(cgImage: thumbnail).jpegData(compressionQuality: 0.84)
      else {
        status = "Some images could not be loaded. Download them and try again."
        return
      }
      let imageURL = imageDirectory.appendingPathComponent("page-\(index).jpg")
      do { try jpeg.write(to: imageURL, options: .atomic) } catch {
        status = "Could not prepare an image for the PDF. \(error.localizedDescription)"
        return
      }
      imageURLs.append(imageURL)
    }
    guard !imageURLs.isEmpty else {
      status = "Select at least one image to create a PDF."
      return
    }
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(
      "images-\(UUID().uuidString).pdf")
    let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 612, height: 792))
    do {
      try renderer.writePDF(to: url) { context in
        for imageURL in imageURLs {
          autoreleasepool {
            guard let image = UIImage(contentsOfFile: imageURL.path) else { return }
            context.beginPage()
            let bounds = context.pdfContextBounds.insetBy(dx: 24, dy: 24)
            let scale = min(bounds.width / image.size.width, bounds.height / image.size.height)
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            image.draw(
              in: CGRect(
                x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2,
                width: size.width, height: size.height))
          }
        }
      }
      share = ShareFile(url: url)
      status = "PDF created successfully."
      store.recordToolRun()
    } catch { status = error.localizedDescription }
  }
  private func extractPDF(_ url: URL) async {
    guard !processing else { return }
    processing = true
    let scoped = url.startAccessingSecurityScopedResource()
    defer {
      if scoped { url.stopAccessingSecurityScopedResource() }
      processing = false
    }
    do {
      let result = try await PDFService.readDocument(from: url)
      let output = try PDFService.exportPlainText(result.text)
      share = ShareFile(url: output)
      status = result.notice ?? "Text exported successfully as a .txt file."
      store.recordToolRun()
    } catch { status = error.localizedDescription }
  }
}
