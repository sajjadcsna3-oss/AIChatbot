import PDFKit
import SwiftUI
import UniformTypeIdentifiers

struct PDFScanner: View {
  @EnvironmentObject private var store: AppStore
  let navigate: (Route) -> Void
  @State private var importing = false
  @State private var showDocument = false
  @State private var share: ShareFile?
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "PDF Scanner")
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          Text("Upload a PDF. AI reads it and gives a summary.").foregroundStyle(Brand.muted)
          if let pdf = store.pdf {
            Card {
              VStack(alignment: .leading, spacing: 10) {
                Label(pdf.name, systemImage: "doc.fill").font(.headline).foregroundStyle(Brand.text)
                Text("\(pdf.pages) pages • Processed").font(.caption).foregroundStyle(Brand.muted)
                Text(pdf.extractionNotice ?? "All readable pages processed").font(.caption)
                  .foregroundStyle(Brand.muted)
                Button("View PDF") { showDocument = true }.font(.subheadline.bold())
              }
            }
            Card {
              VStack(alignment: .leading, spacing: 12) {
                Label(
                  pdf.summaryIsAI ? "AI Summary" : "Local Text Preview", systemImage: "sparkles"
                ).font(.headline).foregroundStyle(Brand.purple)
                Text(pdf.summary).font(.subheadline).foregroundStyle(Brand.text).textSelection(
                  .enabled)
              }
            }
            SectionTitle(title: "Quick Inquiries")
            Button("Ask questions about this PDF  →") { navigate(.pdfQuestions) }
              .font(.headline).foregroundStyle(Brand.purple).frame(maxWidth: .infinity).padding(18)
              .background(.white, in: RoundedRectangle(cornerRadius: 18))
            PrimaryButton(title: "Export Summary", icon: "ExportIcon") {
              if let url = store.exportPDF(pdf.summary, title: pdf.name + " Summary") {
                share = ShareFile(url: url)
              }
            }
          } else {
            EmptyState(
              icon: "PdfIcon", title: "No PDF uploaded",
              detail: "Choose a PDF to extract text, read a summary, and ask questions.")
          }
          PrimaryButton(title: store.isBusy ? "Processing..." : "Upload PDF", icon: "PdfIcon") {
            importing = true
          }
          .disabled(store.isBusy)
          Text(
            "Text extraction and OCR run on your device. AI summary requires an internet connection."
          )
          .font(.caption).foregroundStyle(Brand.muted)
        }.padding(20)
      }
    }.background(Brand.background)
      .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf]) { result in
        if case .success(let url) = result { Task { await store.importPDF(url) } }
        if case .failure(let error) = result { store.errorMessage = error.localizedDescription }
      }
      .sheet(isPresented: $showDocument) {
        if let url = store.pdfURL { PDFPreview(url: url) }
      }
      .sheet(item: $share) { ShareSheet(items: [$0.url]) }
  }
}

struct PDFPreview: UIViewRepresentable {
  let url: URL
  func makeUIView(context: Context) -> PDFView {
    let view = PDFView()
    view.autoScales = true
    view.document = PDFDocument(url: url)
    return view
  }
  func updateUIView(_ view: PDFView, context: Context) {}
}

struct PDFQuestionsView: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  @State private var question = ""
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Document Viewer", back: { dismiss() })
      if let pdf = store.pdf {
        HStack {
          AssetIcon(name: "PdfIcon")
          VStack(alignment: .leading) {
            Text(pdf.name).font(.headline)
            Text("\(pdf.pages) pages • Indexed & Ready").font(.caption).foregroundStyle(Brand.muted)
          }
          Spacer()
        }.padding(17).background(.white, in: RoundedRectangle(cornerRadius: 18)).padding(18)
        ScrollView {
          VStack(alignment: .leading, spacing: 15) {
            ForEach(pdf.questions) { item in
              HStack {
                if item.role == "user" { Spacer(minLength: 50) }
                Text(item.text).font(.subheadline).textSelection(.enabled)
                  .foregroundStyle(item.role == "user" ? .white : Brand.text)
                  .padding(15).background(
                    item.role == "user" ? Brand.purple : .white,
                    in: RoundedRectangle(cornerRadius: 18))
                if item.role != "user" { Spacer(minLength: 50) }
              }
            }
            if pdf.questions.isEmpty {
              EmptyState(
                icon: "PdfIcon", title: "Ask about your PDF",
                detail: "Questions are answered from the extracted document text.")
              ForEach(
                [
                  "Summarize key terms", "What are the important dates?",
                  "What are the payment terms?",
                ], id: \.self
              ) { sample in
                Button(sample) { ask(sample) }.font(.subheadline).padding(10).background(
                  .white, in: Capsule()
                ).disabled(store.isBusy)
              }
            }
            if store.isBusy { ProgressView("Reading document...") }
            if let failure = store.pdfFailure, failure.threadID == pdf.id {
              VStack(alignment: .leading, spacing: 8) {
                Text(failure.message).font(.subheadline).foregroundStyle(Brand.muted)
                Button("Retry") { Task { await store.retryPDF() } }.disabled(store.isBusy)
              }.padding().background(.white, in: RoundedRectangle(cornerRadius: 16))
            }
          }.padding(18)
        }
        ChatComposer(
          text: $question, placeholder: "Ask a question about this PDF...", isSending: store.isBusy,
          allowsAttachments: false
        ) { prompt, _ in ask(prompt) }
        .frame(maxWidth: 900).frame(maxWidth: .infinity)
      } else {
        EmptyState(
          icon: "PdfIcon", title: "No PDF selected", detail: "Upload a PDF in the scanner first."
        ).padding(20)
        Spacer()
      }
    }.background(Brand.background)
  }
  private func ask(_ rawQuestion: String? = nil) {
    let text = (rawQuestion ?? question).trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty, !store.isBusy else { return }
    question = ""
    Task { await store.askPDF(text) }
  }
}
