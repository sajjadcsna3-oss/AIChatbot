import SwiftUI

struct VoiceChatView: View {
  @EnvironmentObject var chatVM: ChatViewModel
  @EnvironmentObject var state: AppState
  @StateObject private var voice = VoiceChatViewModel()
  @State private var lastSpokenID: UUID?

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Voice Chat").font(.system(size: 22, weight: .bold)).foregroundColor(.appInk)
      Text("Speak your question, then send the transcript to the assistant.")
        .foregroundColor(.appMuted)
      if !state.voiceInputEnabled {
        Text("Voice input is turned off in Settings.").foregroundColor(.appMuted)
      }
      TextEditor(text: $voice.transcript)
        .font(.system(size: 16)).frame(height: 110).padding(10)
        .background(Color.appPurpleSoft).clipShape(RoundedRectangle(cornerRadius: 16))
      HStack {
        ToolRunButton(title: voice.isRecording ? "Stop Recording" : "Start Recording") {
          if voice.isRecording { voice.stop() } else { voice.start() }
        }
        .disabled(!state.voiceInputEnabled)
        ToolRunButton(title: "Send") {
          voice.stop()
          chatVM.send(voice.transcript)
        }
        .disabled(
          voice.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || chatVM.isSending)
        Toggle("Read replies aloud", isOn: $voice.speaksReplies)
          .toggleStyle(.switch)
      }
      if chatVM.isSending { ProgressView("Waiting for reply...") }
      if let error = voice.errorMessage ?? chatVM.lastError { Text(error).foregroundColor(.red) }
      if let reply = chatVM.messages.last, !reply.isUser {
        Text(reply.text).textSelection(.enabled)
          .padding(16).frame(maxWidth: .infinity, alignment: .leading).appCard()
      }
    }
    .onChange(of: chatVM.messages.count) { _, _ in
      guard let message = chatVM.messages.last, !message.isUser,
        message.id != lastSpokenID
      else { return }
      lastSpokenID = message.id
      voice.speak(message.text)
    }
    .onDisappear { voice.stop() }
  }
}
