import PhotosUI
import SwiftUI
import UIKit

struct TextToolView: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  @StateObject private var voice = VoiceInput()
  let kind: ToolKind
  @State private var input = ""
  @State private var output = ""
  @State private var selectedPhoto: PhotosPickerItem?
  @State private var share: ShareFile?
  @State private var selectedThreadID = ""
  @State private var selectedLanguage = "Urdu"
  @AppStorage("lumina.voiceEnabled") private var voiceEnabled = true
  private static let languages = [
    "English", "Urdu", "Arabic", "Spanish", "French", "German", "Chinese", "Hindi", "Turkish",
    "Persian",
    "Portuguese", "Russian", "Japanese", "Korean", "Italian", "Bengali", "Dutch", "Indonesian",
    "Vietnamese", "Thai",
    "Polish", "Ukrainian", "Romanian", "Greek", "Hebrew", "Malay", "Swahili", "Tamil", "Telugu",
    "Punjabi",
    "Marathi", "Gujarati", "Kannada", "Malayalam", "Nepali", "Sinhala", "Pashto", "Dari", "Hausa",
    "Yoruba",
  ]

  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: kind.rawValue, back: { dismiss() })
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          AssetIcon(name: kind.icon, size: 38)
            .frame(width: 52, height: 52, alignment: .leading)
          Text(kind.rawValue).font(.system(size: 28, weight: .bold)).foregroundStyle(Brand.text)
          Text(kind.subtitle).foregroundStyle(Brand.muted)
          if kind == .imageText {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
              Label("Choose a photo", systemImage: "photo").font(.headline).frame(
                maxWidth: .infinity
              ).padding(18).background(.white, in: RoundedRectangle(cornerRadius: 18))
            }
            result
          } else if kind == .export {
            if store.threads.isEmpty {
              EmptyState(
                icon: "HistoryIcon", title: "No chats to export",
                detail: "Start a conversation, then return here to export it.")
            } else {
              Picker("Choose chat", selection: $selectedThreadID) {
                Text("Select a chat").tag("")
                ForEach(store.threads) { thread in Text(thread.title).tag(thread.id) }
              }.padding().background(.white, in: RoundedRectangle(cornerRadius: 16))
              PrimaryButton(title: "Export selected chat", icon: "ExportIcon") { exportChat() }
                .disabled(selectedThreadID.isEmpty)
            }
          } else {
            if kind == .translator {
              Picker("Translate to", selection: $selectedLanguage) {
                ForEach(Self.languages, id: \.self) { Text($0).tag($0) }
              }
              .pickerStyle(.menu).padding(12).background(
                .white, in: RoundedRectangle(cornerRadius: 14))
            }
            if kind == .voice {
              Button {
                voice.recording ? voice.finish() : (voice.isActive ? voice.stop() : voice.start())
              } label: {
                Label(
                  voice.recording ? "Stop recording" : "Tap to speak",
                  systemImage: voice.recording ? "stop.circle.fill" : "mic.fill"
                )
                .font(.headline).frame(maxWidth: .infinity).padding(18)
                .foregroundStyle(.white).background(Brand.gradient, in: Capsule())
              }
              .disabled(!voiceEnabled || store.isBusy)
              if !voiceEnabled {
                Text("Voice input is turned off in Settings.").font(.caption).foregroundStyle(
                  Brand.muted)
              }
              if let error = voice.errorMessage { Text(error).font(.caption).foregroundStyle(.red) }
            }
            TextEditor(text: kind == .voice ? $voice.transcript : $input)
              .scrollContentBackground(.hidden)
              .frame(minHeight: 165).padding(13)
              .background(.white, in: RoundedRectangle(cornerRadius: 20))
              .overlay(alignment: .topLeading) {
                if kind != .voice && input.isEmpty {
                  Text(
                    kind == .translator
                      ? "Enter text to translate..." : "Paste or type your text here..."
                  )
                  .foregroundStyle(Brand.muted).padding(20).allowsHitTesting(false)
                }
              }
            PrimaryButton(
              title: store.isBusy
                ? "Working..." : kind == .voice ? "Ask AI" : "Run \(kind.rawValue)", icon: kind.icon
            ) {
              run()
            }.disabled(store.isBusy || voice.isActive)
            result
          }
        }.padding(20)
      }
    }.background(Brand.background)
      .onChange(of: selectedPhoto) { _, item in
        Task {
          guard let data = try? await item?.loadTransferable(type: Data.self),
            let image = UIImage(data: data)
          else { return }
          do {
            let text = try await OCRService.recognize(image)
            output = text.isEmpty ? "No text found." : text
            if !text.isEmpty { store.recordToolRun() }
          } catch { store.errorMessage = error.localizedDescription }
        }
      }
      .sheet(item: $share) { ShareSheet(items: [$0.url]) }
      .onDisappear { voice.stop() }
      .onChange(of: voiceEnabled) { _, enabled in if !enabled { voice.stop() } }
  }

  private var result: some View {
    Group {
      if !output.isEmpty {
        Card {
          VStack(alignment: .leading, spacing: 12) {
            Text("Result").font(.headline).foregroundStyle(Brand.purple)
            Text(output).font(.subheadline).foregroundStyle(Brand.text).textSelection(.enabled)
            HStack {
              Button("Copy") { UIPasteboard.general.string = output }
              if kind == .voice { Button("Listen") { voice.speak(output) } }
              Spacer()
              Button("Export PDF") {
                if let url = store.exportPDF(output, title: kind.rawValue) {
                  share = ShareFile(url: url)
                }
              }
            }.font(.caption.bold())
          }
        }
      }
    }
  }
  private func run() {
    let text = kind == .voice ? voice.transcript : input
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
    voice.stop()
    let prompt =
      kind == .translator
      ? "Translate the following text to \(selectedLanguage). Preserve meaning and formatting.\n\n\(text)"
      : text
    Task { output = await store.runTool(kind: kind.requestKind, prompt: prompt) ?? "" }
  }
  private func exportChat() {
    guard let thread = store.threads.first(where: { $0.id == selectedThreadID }) else { return }
    let transcript = thread.messages.map { "\($0.role.capitalized): \($0.text)" }.joined(
      separator: "\n\n")
    if let url = store.exportPDF(transcript, title: thread.title) { share = ShareFile(url: url) }
  }
}
