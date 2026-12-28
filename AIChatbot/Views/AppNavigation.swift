import SwiftUI
import UIKit

struct DeviceAdaptiveContentWidth: ViewModifier {
  private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

  func body(content: Content) -> some View {
    content
      .frame(maxWidth: isPad ? 1120 : .infinity, alignment: .topLeading)
      .frame(maxWidth: .infinity, alignment: .top)
  }
}

enum AppTab: String, CaseIterable, Identifiable {
  case chat = "Chat"
  case tools = "Tools"
  case coin = "Coin"
  case pdf = "PDF"
  case settings = "Settings"
  var id: String { rawValue }
  var assetName: String {
    switch self {
    case .chat: "BottomChatIcon"
    case .tools: "BottomToolsIcon"
    case .coin: "BottomCoinIcon"
    case .pdf: "BottomPDFIcon"
    case .settings: "BottomSettingsIcon"
    }
  }
  var tint: Color {
    switch self {
    case .chat: Color(red: 0.30, green: 0.53, blue: 0.91)
    case .tools: Brand.purple
    case .coin: Color(red: 0.94, green: 0.62, blue: 0.16)
    case .pdf: Color(red: 0.60, green: 0.35, blue: 0.83)
    case .settings: Color(red: 0.20, green: 0.65, blue: 0.84)
    }
  }
}

enum ToolKind: String, CaseIterable, Identifiable, Hashable {
  case coin = "Coin Scanner"
  case pdf = "PDF Scanner"
  case summary = "Summarizer"
  case translator = "Translator"
  case grammar = "Grammar Fixer"
  case voice = "Voice Chat"
  case imageText = "Image-to-Text"
  case export = "Export PDF"
  case pdfConverter = "PDF Converter"
  var id: String { rawValue }
  var icon: String {
    switch self {
    case .coin: "CoinIcon"
    case .pdf: "PDFScannerIcon"
    case .summary: "AiIcon"
    case .translator: "TranslatorIcon"
    case .grammar: "GrammarIcon"
    case .voice: "VoiceIcon"
    case .imageText: "ImageIcon"
    case .export: "ExportIcon"
    case .pdfConverter: "ConverterIcon"
    }
  }
  var subtitle: String {
    switch self {
    case .coin: "Scan a coin, get value and details"
    case .pdf: "Summary and questions from a PDF"
    case .summary: "Short summary of long text"
    case .translator: "English, Urdu and more"
    case .grammar: "Fix grammar and improve writing"
    case .voice: "Talk with AI naturally"
    case .imageText: "Extract text from photos"
    case .export: "Export a chat to PDF"
    case .pdfConverter: "Images and PDFs to shareable files"
    }
  }
  var requestKind: String {
    switch self {
    case .summary: "summarize"
    case .translator: "translate"
    case .grammar: "grammar"
    default: "chat"
    }
  }
}

enum Route: Hashable {
  case chat, history, usage, coinDetails, coinCollection, pdfQuestions, pro
  case tool(ToolKind)
}
