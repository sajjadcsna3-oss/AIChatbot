import AVFoundation
import Combine
import Speech
import SwiftUI

@MainActor
final class VoiceInput: ObservableObject {
  @Published var transcript = ""
  @Published private(set) var recording = false
  @Published private(set) var isStarting = false
  @Published private(set) var isFinishing = false
  @Published var errorMessage: String?
  var isActive: Bool { recording || isStarting || isFinishing }
  private let engine = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var recognizer: SFSpeechRecognizer?
  private let speaker = AVSpeechSynthesizer()
  private var sessionID = UUID()
  private var tapInstalled = false
  private var finishTask: Task<Void, Never>?

  func start() {
    guard !isActive else { return }
    stop()
    transcript = ""
    errorMessage = nil
    isStarting = true
    let id = sessionID
    SFSpeechRecognizer.requestAuthorization { [weak self] status in
      Task { @MainActor in
        guard let self, self.sessionID == id, self.isStarting else { return }
        guard status == .authorized else {
          self.errorMessage =
            "Enable Speech Recognition for this app in Settings to use voice input."
          self.stop()
          return
        }
        AVAudioApplication.requestRecordPermission { [weak self] allowed in
          Task { @MainActor [weak self] in
            guard let self, self.sessionID == id, self.isStarting else { return }
            if allowed {
              self.beginRecording(id: id)
            } else {
              self.errorMessage = "Enable Microphone access for this app in Settings."
              self.stop()
            }
          }
        }
      }
    }
  }

  private func beginRecording(id: UUID) {
    do {
      let locale =
        UserDefaults.standard.string(forKey: "lumina.language") == "Urdu" ? "ur-PK" : "en-US"
      guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: locale)),
        recognizer.isAvailable
      else {
        errorMessage =
          "Speech recognition is unavailable for the selected language on this device. You can still type your message."
        stop()
        return
      }
      self.recognizer = recognizer
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(
        .playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
      try session.setActive(true)
      let request = SFSpeechAudioBufferRecognitionRequest()
      request.shouldReportPartialResults = true
      self.request = request
      let input = engine.inputNode
      let format = input.outputFormat(forBus: 0)
      guard format.sampleRate > 0, format.channelCount > 0 else {
        errorMessage = "No microphone is available. Check your audio input and try again."
        stop()
        return
      }
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
        request.append(buffer)
      }
      tapInstalled = true
      engine.prepare()
      try engine.start()
      isStarting = false
      recording = true
      task = recognizer.recognitionTask(with: request) { [weak self] result, error in
        Task { @MainActor in
          guard let self, self.sessionID == id else { return }
          if let text = result?.bestTranscription.formattedString { self.transcript = text }
          if result?.isFinal == true {
            self.stop()
          } else if let error {
            if !self.isFinishing { self.errorMessage = error.localizedDescription }
            self.stop()
          }
        }
      }
    } catch {
      errorMessage = error.localizedDescription
      stop()
    }
  }

  private func stopCapture() {
    engine.stop()
    if tapInstalled {
      engine.inputNode.removeTap(onBus: 0)
      tapInstalled = false
    }
  }

  // Final audio
  func finish() {
    guard recording else {
      stop()
      return
    }
    stopCapture()
    recording = false
    isFinishing = true
    request?.endAudio()
    let id = sessionID
    finishTask = Task { [weak self] in
      try? await Task.sleep(for: .seconds(1.5))
      guard !Task.isCancelled, let self, self.sessionID == id else { return }
      self.stop()
    }
  }

  func stop() {
    sessionID = UUID()
    finishTask?.cancel()
    finishTask = nil
    stopCapture()
    request?.endAudio()
    task?.cancel()
    request = nil
    task = nil
    recognizer = nil
    recording = false
    isStarting = false
    isFinishing = false
    speaker.stopSpeaking(at: .immediate)
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }

  func speak(_ text: String) {
    stop()
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
      try session.setActive(true)
      speaker.speak(AVSpeechUtterance(string: text))
    } catch { errorMessage = error.localizedDescription }
  }
}
