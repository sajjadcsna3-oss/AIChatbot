import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ChatComposer: View {
  @EnvironmentObject private var store: AppStore
  @Binding var text: String
  let placeholder: String
  var isSending = false
  var allowsAttachments = true
  let send: (String, ChatAttachment?) -> Void
  @FocusState private var isFocused: Bool
  @StateObject private var voice = VoiceInput()
  @State private var importingFile = false
  @State private var attachment: ChatAttachment?
  @AppStorage("lumina.voiceEnabled") private var voiceEnabled = true
  @State private var dictationBase: String?
  @State private var importTask: Task<Void, Never>?
  @State private var isReadingAttachment = false
  @State private var attachmentError: String?

  private var canSend: Bool {
    guard !isSending, !isReadingAttachment, !voice.isActive else { return false }
    return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || attachment != nil
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      if let attachment {
        HStack(spacing: 8) {
          Image(systemName: "doc.text")
            .foregroundStyle(Brand.purple)
          VStack(alignment: .leading, spacing: 2) {
            Text(attachment.name)
              .font(.caption.weight(.semibold))
              .lineLimit(1)
            Text(attachment.notice ?? "Full readable text ready to send")
              .font(.caption2)
              .foregroundStyle(Brand.muted)
          }
          Spacer(minLength: 4)
          Button {
            self.attachment = nil
          } label: {
            Image(systemName: "xmark.circle.fill")
              .foregroundStyle(Brand.muted)
          }
          .buttonStyle(.plain)
          .accessibilityLabel("Remove attached file")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
          Brand.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
      } else if isReadingAttachment {
        HStack(spacing: 8) {
          ProgressView().controlSize(.small)
          Text("Reading file…").font(.caption).foregroundStyle(Brand.muted)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
      }

      HStack(alignment: .bottom, spacing: 8) {
        if allowsAttachments {
          Button {
            guard store.requestPremiumAccessIfNeeded() else { return }
            importingFile = true
          } label: {
            Image(systemName: "plus")
              .font(.system(size: 17, weight: .semibold))
              .foregroundStyle(Brand.muted)
              .frame(width: 34, height: 38)
          }
          .buttonStyle(.plain)
          .disabled(isSending || voice.isActive || isReadingAttachment)
          .accessibilityLabel("Attach a file")
        }

        TextField(placeholder, text: $text, axis: .vertical)
          .lineLimit(1...5)
          .font(.system(size: 16))
          .focused($isFocused)
          .submitLabel(.send)
          .onSubmit { sendIfPossible() }
          .accessibilityLabel("Message AI Assistant")
          .disabled(voice.isActive)

        if voiceEnabled {
          Button {
            toggleRecording()
          } label: {
            Image(systemName: voice.isActive ? "stop.fill" : "mic.fill")
              .font(.system(size: 15, weight: .semibold))
              .foregroundStyle(voice.isActive ? .red : Brand.muted)
              .frame(width: 32, height: 38)
              .background((voice.isActive ? Color.red : Brand.muted).opacity(0.10), in: Circle())
          }
          .buttonStyle(.plain)
          .disabled(isSending || isReadingAttachment)
          .accessibilityLabel(voice.isActive ? "Stop recording" : "Record voice message")
        }

        Button(action: sendIfPossible) {
          Group {
            if isSending {
              ProgressView().tint(.white)
            } else {
              Image(systemName: "arrow.up")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
            }
          }
          .frame(width: 38, height: 38)
          .background(canSend ? Brand.purple : Brand.muted.opacity(0.35), in: Circle())
        }
        .disabled(!canSend)
        .accessibilityLabel(isSending ? "Sending message" : "Send message")
      }
      .frame(minHeight: 42)
      if voice.isActive {
        Text(
          voice.isStarting
            ? "Starting microphone…"
            : voice.isFinishing ? "Finishing transcription…" : "Listening… tap stop when finished"
        )
        .font(.caption).foregroundStyle(Brand.muted).padding(.horizontal, 10)
      }
    }
    .padding(.leading, 10)
    .padding(.trailing, 7)
    .padding(.vertical, 7)
    .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: 24, style: .continuous)
        .stroke(isFocused ? Brand.purple.opacity(0.34) : Brand.purple.opacity(0.12), lineWidth: 1)
    }
    .shadow(color: Brand.purple.opacity(0.08), radius: 10, y: 3)
    .padding(.horizontal, 16)
    .padding(.vertical, 8)
    .animation(.easeInOut(duration: 0.16), value: isFocused)
    .fileImporter(
      isPresented: $importingFile,
      allowedContentTypes: [.pdf, .plainText, .image, .commaSeparatedText, .json, .xml],
      allowsMultipleSelection: false,
      onCompletion: handleFileImport
    )
    .onChange(of: voice.transcript) { _, transcript in
      guard let base = dictationBase else { return }
      text = DocumentContent.appendingDictation(transcript, to: base)
    }
    .onChange(of: voiceEnabled) { _, enabled in
      if !enabled {
        voice.stop()
        dictationBase = nil
      }
    }
    .onDisappear {
      voice.stop()
      dictationBase = nil
      importTask?.cancel()
      isReadingAttachment = false
    }
    .alert(
      "Unable to attach file",
      isPresented: Binding(
        get: { attachmentError != nil },
        set: { if !$0 { attachmentError = nil } }
      )
    ) {
      Button("OK", role: .cancel) { attachmentError = nil }
    } message: {
      Text(attachmentError ?? "")
    }
    .alert(
      "Voice input",
      isPresented: Binding(
        get: { voice.errorMessage != nil },
        set: { if !$0 { voice.errorMessage = nil } }
      )
    ) {
      Button("OK", role: .cancel) { voice.errorMessage = nil }
    } message: {
      Text(voice.errorMessage ?? "")
    }
  }

  private func sendIfPossible() {
    guard canSend else { return }
    let prompt = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard prompt.count <= DocumentContent.maximumMessageCharacters else {
      attachmentError = "Keep your message within 12,000 characters, or attach it as a text file."
      return
    }
    send(prompt.isEmpty ? "Please analyze this file." : prompt, attachment)
    dictationBase = nil
    voice.stop()
    text = ""
    attachment = nil
    isFocused = false
  }

  private func toggleRecording() {
    guard store.requestPremiumAccessIfNeeded() else { return }
    if voice.recording {
      voice.finish()
    } else if voice.isActive {
      voice.stop()
    } else {
      dictationBase = text
      voice.start()
      isFocused = false
    }
  }

  private func handleFileImport(_ result: Result<[URL], Error>) {
    guard case .success(let urls) = result, let url = urls.first else {
      if case .failure(let error) = result, !error.localizedDescription.isEmpty {
        attachmentError = error.localizedDescription
      }
      return
    }
    importTask?.cancel()
    importTask = Task { @MainActor in
      isReadingAttachment = true
      attachmentError = nil
      let secured = url.startAccessingSecurityScopedResource()
      defer {
        if secured { url.stopAccessingSecurityScopedResource() }
        isReadingAttachment = false
      }
      do {
        try DocumentContent.validateFile(url)
        let imported = try await extractAttachment(from: url)
        try Task.checkCancellation()
        attachment = imported
      } catch {
        if !Task.isCancelled { attachmentError = error.localizedDescription }
      }
    }
  }

  private func extractAttachment(from url: URL) async throws -> ChatAttachment {
    let ext = url.pathExtension.lowercased()
    if ext == "pdf" {
      let result = try await PDFService.readDocument(from: url)
      return ChatAttachment(name: url.lastPathComponent, text: result.text, notice: result.notice)
    }
    let type = try url.resourceValues(forKeys: [.contentTypeKey]).contentType
    let contents: String
    if type?.conforms(to: .image) == true {
      guard let image = UIImage(contentsOfFile: url.path) else { throw AppError.invalidImage }
      contents = try await OCRService.recognize(image)
    } else {
      contents = try await Task.detached(priority: .userInitiated) {
        try String(contentsOf: url, encoding: .utf8)
      }.value
    }
    try DocumentContent.validateText(contents)
    return ChatAttachment(name: url.lastPathComponent, text: contents)
  }
}
