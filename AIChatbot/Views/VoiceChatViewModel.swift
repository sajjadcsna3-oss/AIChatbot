import AVFoundation
import Combine
import Speech

@MainActor
final class VoiceChatViewModel: ObservableObject {
  @Published var transcript = ""
  @Published var isRecording = false
  @Published var errorMessage: String?
  @Published var speaksReplies = true

  private let engine = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var recognition: SFSpeechRecognitionTask?
  private let speaker = AVSpeechSynthesizer()

  func start() {
    SFSpeechRecognizer.requestAuthorization { [weak self] status in
      Task { @MainActor in
        guard let self else { return }
        guard status == .authorized else {
          self.errorMessage = "Speech recognition is not allowed. Enable it in System Settings."
          return
        }
        AVCaptureDevice.requestAccess(for: .audio) { allowed in
          Task { @MainActor in

            if allowed {
              self.beginRecording()
            } else {
              self.errorMessage = "Microphone access was denied. Enable it in System Settings."
            }
          }
        }
      }
    }
  }

  private func beginRecording() {
    guard !isRecording else { return }
    guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US")),
      recognizer.isAvailable
    else {
      errorMessage = "Speech recognition is unavailable right now."
      return
    }
    do {
      transcript = ""
      errorMessage = nil
      let request = SFSpeechAudioBufferRecognitionRequest()
      request.shouldReportPartialResults = true
      self.request = request
      let input = engine.inputNode
      let format = input.outputFormat(forBus: 0)
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
        request.append(buffer)
      }
      engine.prepare()
      try engine.start()
      isRecording = true
      recognition = recognizer.recognitionTask(with: request) { [weak self] result, error in
        Task { @MainActor in
          if let result { self?.transcript = result.bestTranscription.formattedString }
          if let error { self?.errorMessage = error.localizedDescription }
        }
      }
    } catch {
      engine.inputNode.removeTap(onBus: 0)
      errorMessage = error.localizedDescription
    }
  }

  func stop() {
    guard isRecording else { return }
    engine.stop()
    engine.inputNode.removeTap(onBus: 0)
    request?.endAudio()
    recognition?.cancel()
    recognition = nil
    request = nil
    isRecording = false
  }

  func speak(_ text: String) {
    guard speaksReplies else { return }
    speaker.stopSpeaking(at: .immediate)
    speaker.speak(AVSpeechUtterance(string: text))
  }
}
