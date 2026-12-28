import Combine
import SwiftUI

@MainActor
final class ToolsViewModel: ObservableObject {
  enum ToolAction {
    case summarize
    case translate(String)
    case fixGrammar
  }

  @Published var toolInput = ""
  @Published var toolOutput = ""
  @Published var isToolRunning = false
  @Published var errorMessage: String?

  private let appState: AppState
  private let history: HistoryViewModel

  init(appState: AppState, history: HistoryViewModel) {
    self.appState = appState
    self.history = history
  }

  func runTool(_ action: ToolAction) {
    let input = toolInput.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !isToolRunning else { return }
    guard !input.isEmpty else {
      errorMessage = "Enter some text first."
      return
    }
    isToolRunning = true
    toolOutput = ""
    errorMessage = nil
    Task {
      let result: String
      do {
        switch action {
        case .summarize:
          result = try await ChatAPIService.summarize(input)
        case .translate(let language):
          result = try await ChatAPIService.translate(input, to: language)
        case .fixGrammar:
          result = try await ChatAPIService.fixGrammar(input)
        }
        appState.toolsRun += 1
        if appState.saveHistory {
          let source: String
          switch action {
          case .summarize: source = "Summarizer"
          case .translate: source = "Translator"
          case .fixGrammar: source = "Grammar Fixer"
          }
          history.save(title: String(input.prefix(70)), source: source, detail: result)
        }
        toolOutput = result
      } catch {
        errorMessage = error.localizedDescription
      }
      isToolRunning = false
    }
  }
}
