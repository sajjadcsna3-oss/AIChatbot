import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ToolDetailView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var historyVM: HistoryViewModel
  @Environment(\.dismiss) var dismiss
  let tool: ToolKind
  @State private var ocrText = ""
  @State private var isOCRRunning = false

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        TabHeader(
          icon: tool.icon, title: tool.title, subtitle: tool.subtitle, assetName: tool.assetName)
        Spacer()
        BackButton("Back to Tools") { dismiss() }
      }
      switch tool {
      case .coinScanner:
        Text("Open Coin Scanner from the left menu — Front, then Back, then Result.").font(
          .system(size: 15))
        Button("Open Coin Scanner") {
          state.menu = .coinScanner
          dismiss()
        }
        .buttonStyle(.plain).font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
        .padding(.horizontal, 24).frame(height: 48).background(AppTheme.mainGradient).clipShape(
          Capsule())
      case .pdfScanner:
        Text("Open PDF Scanner from the left menu — upload a PDF for summary + questions.").font(
          .system(size: 15))
        Button("Open PDF Scanner") {
          state.menu = .pdfScanner
          dismiss()
        }
        .buttonStyle(.plain).font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
        .padding(.horizontal, 24).frame(height: 48).background(AppTheme.mainGradient).clipShape(
          Capsule())
      case .summarizer, .translator, .grammarFixer:
        TextToolView(tool: tool)
      case .voiceChat:
        VoiceChatView()
      case .imageToText:
        Text("Pick an image — text is read on your Mac with Vision, nothing is uploaded.")
          .font(.system(size: 15)).foregroundColor(.appMuted)
        Button(isOCRRunning ? "Reading..." : "Choose Image") { runOCR() }
          .buttonStyle(.plain).font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
          .padding(.horizontal, 24).frame(height: 48).background(AppTheme.mainGradient).clipShape(
            Capsule()
          )
          .disabled(isOCRRunning)
        if !ocrText.isEmpty {
          Text(ocrText).font(.system(size: 15)).textSelection(.enabled)
            .padding(16).frame(maxWidth: .infinity, alignment: .leading).appCard()
        }
      case .exportPDF:
        Text(
          historyVM.savedChats.isEmpty
            ? "Save a chat or tool result first." : "Exports all saved activity as one PDF file."
        ).font(.system(size: 15))
        Button("Export all as PDF") { historyVM.exportAllAsPDF() }
          .buttonStyle(.plain).font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
          .padding(.horizontal, 24).frame(height: 48).background(AppTheme.mainGradient).clipShape(
            Capsule()
          )
          .disabled(historyVM.savedChats.isEmpty)
      case .pdfConverter:
        PDFConverterView()
      }
      Spacer()
    }
    .padding(28)
  }

  private func runOCR() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.png, .jpeg]
    panel.begin { response in
      guard response == .OK, let url = panel.url else { return }
      Task { @MainActor in
        isOCRRunning = true
        ocrText = await OCRService.recognizeText(in: url) ?? "No text found in this image."
        isOCRRunning = false
      }
    }
  }
}
