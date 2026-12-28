import SwiftUI

enum ToolKind: String, CaseIterable, Identifiable {
  case coinScanner, pdfScanner, summarizer, translator
  case grammarFixer, voiceChat, imageToText, exportPDF, pdfConverter

  var id: String { rawValue }

  var title: String {
    switch self {
    case .coinScanner: return "Coin Scanner"
    case .pdfScanner: return "PDF Scanner"
    case .summarizer: return "Summarizer"
    case .translator: return "Translator"
    case .grammarFixer: return "Grammar Fixer"
    case .voiceChat: return "Voice Chat"
    case .imageToText: return "Image-to-Text"
    case .exportPDF: return "Export PDF"
    case .pdfConverter: return "PDF Converter"
    }
  }

  var subtitle: String {
    switch self {
    case .coinScanner: return "Scan a coin, get value and details"
    case .pdfScanner: return "Summary and questions from a PDF"
    case .summarizer: return "Short summary of long text"
    case .translator: return "English and Urdu"
    case .grammarFixer: return "Fix grammar and improve writing"
    case .voiceChat: return "Talk with AI by voice"
    case .imageToText: return "Extract text from an image"
    case .exportPDF: return "Export any chat as PDF"
    case .pdfConverter: return "Convert images to PDF or PDF to text"
    }
  }

  var icon: String {
    switch self {
    case .coinScanner: return "circle.stack.fill"
    case .pdfScanner: return "doc.text.fill"
    case .summarizer: return "list.bullet.rectangle"
    case .translator: return "a.square.fill"
    case .grammarFixer: return "a.magnify"
    case .voiceChat: return "mic.fill"
    case .imageToText: return "photo.fill"
    case .exportPDF: return "square.and.arrow.down.fill"
    case .pdfConverter: return "arrow.left.arrow.right.doc.on.clipboard"
    }
  }

  var assetName: String {
    switch self {
    case .coinScanner: return "CoinIcon"
    case .pdfScanner: return "PdfIcon"
    case .summarizer: return "AiIcon"
    case .translator: return "TranslatorIcon"
    case .grammarFixer: return "GrammarIcon"
    case .voiceChat: return "VoiceIcon"
    case .imageToText: return "ImageIcon"
    case .exportPDF: return "ExportIcon"
    case .pdfConverter: return "ConverterIcon"
    }
  }

  var tint: Color {
    switch self {
    case .coinScanner: return .orange
    case .pdfScanner: return .red
    case .summarizer: return .blue
    case .translator: return .purple
    case .grammarFixer: return .green
    case .voiceChat: return .purple
    case .imageToText: return .teal
    case .exportPDF: return .orange
    case .pdfConverter: return .blue
    }
  }
}
