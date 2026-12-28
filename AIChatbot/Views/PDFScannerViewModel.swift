import AppKit
import Combine
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class PDFScannerViewModel: ObservableObject {
  @Published var pdfURL: URL?
  @Published var pdfTitle = ""
  @Published var pageCount = 0
  @Published var fileSizeText = ""
  @Published var isProcessed = false
  @Published var isWorking = false
  @Published var summary = ""
  @Published var questions: [PDFQuestion] = []
  @Published var errorMessage: String?

  var hasExtractedText: Bool { !extractedText.isEmpty }

  private var extractedText = ""
  private let history: HistoryViewModel
  private let appState: AppState
  private var historyID = UUID()

  init(history: HistoryViewModel, appState: AppState) {
    self.history = history
    self.appState = appState
  }

  func pickPDF() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [UTType.pdf]
    panel.allowsMultipleSelection = false
    panel.message = "Choose a PDF to summarize"
    panel.begin { [weak self] response in
      guard let self, response == .OK, let url = panel.url else { return }
      Task { @MainActor in self.load(url: url) }
    }
  }

  func load(url: URL) {
    reset()
    guard PDFService.pageCount(of: url) > 0 else {
      errorMessage = "This file is not a readable PDF. Please choose a valid PDF document."
      return
    }
    pdfURL = url
    pdfTitle = url.lastPathComponent
    pageCount = PDFService.pageCount(of: url)
    fileSizeText = PDFService.fileSizeText(of: url)
    isWorking = true
    Task {
      let text = await PDFService.extractTextWithOCR(from: url)
      guard !Task.isCancelled, pdfURL == url else { return }
      isWorking = false
      extractedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !extractedText.isEmpty else {
        isProcessed = true
        errorMessage =
          "No readable text was found. This PDF may be encrypted or contain very low-quality scans."
        return
      }
      isProcessed = true
      errorMessage = nil
      summarize()
    }
  }

  func summarize() {
    guard !extractedText.isEmpty, !isWorking else { return }
    isWorking = true
    errorMessage = nil
    Task {
      do {
        summary = try await ChatAPIService.summarize(extractedText)
        appState.toolsRun += 1
        if appState.saveHistory {
          history.save(
            id: historyID, title: pdfTitle + " summary", source: "PDF Scanner", detail: summary)
        }
      } catch {
        errorMessage = error.localizedDescription
      }
      isWorking = false
    }
  }

  func ask(_ raw: String) {
    let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty, !isWorking, !extractedText.isEmpty else { return }
    questions.append(PDFQuestion(isUser: true, text: text))
    isWorking = true
    errorMessage = nil
    Task {
      let answer: String
      do {
        answer = try await ChatAPIService.answer(text, from: extractedText)
        questions.append(PDFQuestion(isUser: false, text: answer))
        if appState.saveHistory {
          history.save(
            id: historyID, title: pdfTitle + " questions", source: "PDF Scanner",
            detail: summary,
            messages: questions.map { ChatMessage(isUser: $0.isUser, text: $0.text) })
        }
      } catch {
        errorMessage = error.localizedDescription
      }
      isWorking = false
    }
  }

  func regenerateLastAnswer() {
    guard !isWorking, let question = questions.last(where: { $0.isUser }) else { return }
    if questions.last?.isUser == false { questions.removeLast() }
    if questions.last?.isUser == true { questions.removeLast() }
    ask(question.text)
  }

  func openPDF() {
    guard let pdfURL else { return }
    NSWorkspace.shared.open(pdfURL)
  }

  func exportSummary() {
    guard !summary.isEmpty else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.pdf]
    panel.nameFieldStringValue =
      pdfTitle.replacingOccurrences(of: ".pdf", with: "") + "-Summary.pdf"
    panel.begin { [weak self] response in
      guard let self, response == .OK, let url = panel.url else { return }
      if !PDFService.makeTextPDF(title: pdfTitle + " — Summary", body: summary).write(to: url) {
        errorMessage = "Could not save the summary PDF."
      }
    }
  }

  func reset() {
    pdfURL = nil
    pdfTitle = ""
    pageCount = 0
    fileSizeText = ""
    isProcessed = false
    summary = ""
    questions = []
    extractedText = ""
    errorMessage = nil
    historyID = UUID()
  }
}
