import Combine
import FirebaseAuth
import FirebaseCore
import FirebaseDatabase
import Foundation
import StoreKit
import SwiftUI
import UIKit

@MainActor
final class AppStore: ObservableObject {
  @Published var threads: [ChatThread] = []
  @Published var activeThreadID: String?
  @Published var pdf: PDFRecord?
  @Published var pdfFailure: ChatFailure?
  @Published var pdfURL: URL?
  @Published var coin: CoinResult?
  @Published var coinImage: UIImage?
  @Published var coinBackImage: UIImage?
  @Published var coinScanNotice: String?
  @Published var coinScanError: String?
  @Published var showingSavedCoin = false
  @Published var savedCoins: [CoinResult] = []
  @Published var isBusy = false
  @Published private(set) var sendingChatThreadID: String?
  @Published private(set) var chatProgress = "Thinking..."
  @Published private(set) var chatFailure: ChatFailure?
  var isChatSending: Bool { sendingChatThreadID != nil }
  @Published var errorMessage: String?
  @Published var firebaseStatus = "Connecting"
  @Published var aiStatus = "On demand"
  @Published var usageCount = 0
  @Published var apiCalls = 0
  @Published var tokensUsed = 0
  @Published var userName = "friend"
  @Published var subscribed = false
  @Published private(set) var premiumAccessRequired = false

  private var uid: String?
  private var cloudHandle: DatabaseHandle?
  private var cloudRef: DatabaseReference?
  private var cloudWriteFailed = false
  private let localKey = "lumina.chat.threads.v1"
  private var savesHistory: Bool {
    UserDefaults.standard.object(forKey: "lumina.saveHistory") as? Bool ?? true
  }

  init() {
    if let data = UserDefaults.standard.data(forKey: localKey),
      let saved = try? JSONDecoder().decode([ChatThread].self, from: data)
    {
      threads = saved
    }
    activeThreadID = threads.first?.id
    if let data = UserDefaults.standard.data(forKey: "lumina.coins.v1"),
      let saved = try? JSONDecoder().decode([CoinResult].self, from: data)
    {
      savedCoins = saved
    }
    apiCalls = UserDefaults.standard.integer(forKey: "lumina.apiCalls")
    tokensUsed = UserDefaults.standard.integer(forKey: "lumina.tokensUsed.v2")
    usageCount = UserDefaults.standard.integer(forKey: "lumina.toolsRun.v2")
    userName = UserDefaults.standard.string(forKey: "lumina.userName") ?? "friend"
  }

  func connectFirebase() {
    guard FirebaseApp.app() != nil else {
      firebaseStatus = "Configuration missing"
      return
    }
    if let user = Auth.auth().currentUser {
      attachCloud(user.uid)
      return
    }
    Auth.auth().signInAnonymously { [weak self] result, error in
      Task { @MainActor in
        guard let self else { return }
        if let user = result?.user {
          self.attachCloud(user.uid)
        } else {
          if let error { NSLog("Firebase anonymous sign-in failed: %@", String(reflecting: error)) }
          self.firebaseStatus = "Sign-in unavailable"
        }
      }
    }
  }

  /// Premium gate
  func requestPremiumAccessIfNeeded() -> Bool {
    if subscribed { return true }
    #if DEBUG
      return true
    #else
      premiumAccessRequired = true
      return false
    #endif
  }

  func clearPremiumAccessRequest() {
    premiumAccessRequired = false
  }

  private func attachCloud(_ userID: String) {
    uid = userID
    cloudWriteFailed = false
    firebaseStatus = "Syncing"
    Database.database().reference().child("users").child(userID).child("profile")
      .observeSingleEvent(of: .value) { [weak self] snapshot in
        let name = snapshot.childSnapshot(forPath: "name").value as? String
        Task { @MainActor in
          guard let self else { return }
          if !self.cloudWriteFailed { self.firebaseStatus = "Connected" }
          if let name, !name.isEmpty {
            self.userName = name
            UserDefaults.standard.set(name, forKey: "lumina.userName")
          }
        }
      } withCancel: { [weak self] error in
        NSLog("Firebase profile read failed: %@", String(reflecting: error))
        Task { @MainActor in self?.firebaseStatus = "Sync unavailable" }
      }
    let ref = Database.database().reference().child("users").child(userID).child("threads")
    cloudRef = ref
    guard savesHistory, cloudHandle == nil else { return }
    cloudHandle = ref.observe(.value) { [weak self] snapshot in
      Task { @MainActor in
        guard let self, !self.cloudWriteFailed else { return }
        self.firebaseStatus = "Connected"
      }
      guard let dictionary = snapshot.value as? [String: Any] else { return }
      let remote: [ChatThread] = dictionary.values.compactMap { value in
        guard JSONSerialization.isValidJSONObject(value),
          let data = try? JSONSerialization.data(withJSONObject: value)
        else { return nil }
        return try? JSONDecoder().decode(ChatThread.self, from: data)
      }
      Task { @MainActor in
        guard let self else { return }
        let merged = Dictionary(
          (self.threads + remote).map { ($0.id, $0) },
          uniquingKeysWith: { old, new in
            old.updatedAt > new.updatedAt ? old : new
          })
        self.threads = merged.values.sorted { $0.updatedAt > $1.updatedAt }
        self.persistLocal()
      }
    } withCancel: { [weak self] error in
      NSLog("Firebase chat sync failed: %@", String(reflecting: error))
      Task { @MainActor in self?.firebaseStatus = "Sync unavailable" }
    }
    for thread in threads { syncThread(thread) }
  }

  func updateHistoryPreference(enabled: Bool) {
    if enabled {
      if let uid { attachCloud(uid) }
    } else if let cloudHandle, let cloudRef {
      cloudRef.removeObserver(withHandle: cloudHandle)
      self.cloudHandle = nil
    }
  }

  func newThread() {
    let thread = ChatThread(title: "New chat")
    threads.insert(thread, at: 0)
    activeThreadID = thread.id
    persist(thread)
  }

  func openThread(_ id: String) { activeThreadID = id }

  func togglePin(_ id: String) {
    guard let i = threads.firstIndex(where: { $0.id == id }) else { return }
    threads[i].pinned.toggle()
    threads[i].updatedAt = Date()
    persist(threads[i])
  }

  func deleteThread(_ id: String) {
    threads.removeAll { $0.id == id }
    cloudRef?.child(id).removeValue()
    if activeThreadID == id { activeThreadID = threads.first?.id }
    if savesHistory {
      persistLocal()
    } else if let data = UserDefaults.standard.data(forKey: localKey),
      var saved = try? JSONDecoder().decode([ChatThread].self, from: data)
    {
      saved.removeAll { $0.id == id }
      UserDefaults.standard.set(try? JSONEncoder().encode(saved), forKey: localKey)
    }
  }

  func clearHistory() {
    threads = []
    activeThreadID = nil
    cloudRef?.removeValue()
    UserDefaults.standard.removeObject(forKey: localKey)
  }

  var activeThread: ChatThread? { threads.first { $0.id == activeThreadID } }

  func sendChat(_ raw: String, attachment: ChatAttachment? = nil) async {
    let prompt = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard requestPremiumAccessIfNeeded() else { return }
    guard !prompt.isEmpty, !isBusy, !isChatSending else { return }
    if activeThreadID == nil { newThread() }
    guard let id = activeThreadID, let i = threads.firstIndex(where: { $0.id == id }) else {
      return
    }
    let message = ChatMessage(role: "user", text: prompt, attachment: attachment)
    threads[i].messages.append(message)
    if threads[i].title == "New chat" { threads[i].title = String(prompt.prefix(45)) }
    threads[i].updatedAt = Date()
    persist(threads[i])
    await requestReply(threadID: id, messageID: message.id)
  }

  func retryChat() async {
    guard requestPremiumAccessIfNeeded() else { return }
    guard !isBusy, !isChatSending, let failure = chatFailure,
      failure.threadID == activeThreadID,
      activeThread?.messages.last?.id == failure.messageID
    else { return }
    await requestReply(threadID: failure.threadID, messageID: failure.messageID)
  }

  private func requestReply(threadID: String, messageID: String) async {
    guard let thread = threads.first(where: { $0.id == threadID }),
      let messageIndex = thread.messages.firstIndex(where: { $0.id == messageID })
    else { return }
    let prompt = thread.messages[messageIndex].text
    // Preserve context
    var recent: [String] = []
    var remaining = 20_000
    for message in thread.messages.prefix(messageIndex).suffix(8).reversed() {
      let entry = "\(message.role): \(message.text)"
      guard entry.count <= remaining else { break }
      recent.insert(entry, at: 0)
      remaining -= entry.count
    }
    let attachment = thread.messages.prefix(messageIndex + 1).compactMap(\.attachment).last
    let context = [recent.joined(separator: "\n"), attachment?.context ?? ""].filter { !$0.isEmpty }
      .joined(separator: "\n\n")
    isBusy = true
    sendingChatThreadID = threadID
    chatProgress = "Thinking..."
    chatFailure = nil
    defer {
      isBusy = false
      sendingChatThreadID = nil
    }
    for attempt in 0..<2 {
      do {
        let response = try await AIService.call(
          kind: "chat", prompt: prompt, context: context,
          useAlternateChatModel: attempt > 0)
        recordUsage(response)
        aiStatus = "Ready"
        guard let current = threads.firstIndex(where: { $0.id == threadID }),
          threads[current].messages.last?.id == messageID
        else { return }
        threads[current].messages.append(ChatMessage(role: "assistant", text: response.text))
        threads[current].updatedAt = Date()
        persist(threads[current])
        return
      } catch {
        if attempt == 0, AIService.canRetryChat(error) {
          chatProgress = "Taking a little longer. Retrying..."
          do { try await Task.sleep(for: .seconds(2)) } catch { return }
          continue
        }
        aiStatus = "Unavailable"
        NSLog("Chat AI request failed: %@", String(reflecting: error))
        chatFailure = ChatFailure(
          threadID: threadID, messageID: messageID,
          message: userFacingAIError(error))
        return
      }
    }
  }

  func runTool(kind: String, prompt: String) async -> String? {
    guard requestPremiumAccessIfNeeded() else { return nil }
    guard !isBusy else { return nil }
    isBusy = true
    defer { isBusy = false }
    for attempt in 0..<2 {
      do {
        let response = try await AIService.call(kind: kind, prompt: prompt)
        aiStatus = "Ready"
        recordUsage(response)
        recordToolRun()
        return response.text
      } catch {
        if attempt == 0, AIService.canRetryChat(error) {
          do { try await Task.sleep(for: .seconds(2)) } catch { return nil }
          continue
        }
        aiStatus = "Unavailable"
        NSLog("Tool AI request failed: %@", String(reflecting: error))
        errorMessage = userFacingAIError(error)
        return nil
      }
    }
    return nil
  }

  private func userFacingAIError(_ error: Error) -> String {
    if let appError = error as? AppError { return appError.localizedDescription }
    return AIService.failureMessage(for: error)
  }

  var dayPart: String {
    let hour = Calendar.current.component(.hour, from: Date())
    return hour < 12 ? "Good morning" : (hour < 18 ? "Good afternoon" : "Good evening")
  }

  private func recordUsage(_ response: AIResponse) {
    apiCalls += 1
    tokensUsed += max(0, response.totalTokens)
    UserDefaults.standard.set(apiCalls, forKey: "lumina.apiCalls")
    UserDefaults.standard.set(tokensUsed, forKey: "lumina.tokensUsed.v2")
  }

  func recordToolRun() {
    usageCount += 1
    UserDefaults.standard.set(usageCount, forKey: "lumina.toolsRun.v2")
  }

  func exportPDF(_ text: String, title: String) -> URL? {
    guard requestPremiumAccessIfNeeded() else { return nil }
    guard let url = PDFService.exportText(text, title: title) else {
      errorMessage = "The PDF could not be saved. Check available storage and try again."
      return nil
    }
    recordToolRun()
    return url
  }

  func importPDF(_ url: URL) async {
    guard requestPremiumAccessIfNeeded() else { return }
    guard !isBusy else { return }
    isBusy = true
    defer { isBusy = false }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    do {
      try DocumentContent.validateFile(url)
      let extracted = try await PDFService.readDocument(from: url)
      let localURL = FileManager.default.temporaryDirectory.appendingPathComponent(
        UUID().uuidString + ".pdf")
      try FileManager.default.copyItem(at: url, to: localURL)
      let record = PDFRecord(
        extractionNotice: extracted.notice, name: url.lastPathComponent,
        pages: extracted.pages, text: extracted.text,
        summary: PDFService.extractiveSummary(extracted.text))
      pdf = record
      pdfURL = localURL
      pdfFailure = nil
      recordToolRun()
      do {
        let response = try await AIService.call(
          kind: "pdfSummary", prompt: DocumentContent.context(extracted.text, name: record.name))
        recordUsage(response)
        aiStatus = "Ready"
        guard pdf?.id == record.id else { return }
        pdf?.summary = response.text
        pdf?.summaryIsAI = true
      } catch {
        aiStatus = "Unavailable"
        errorMessage =
          "AI summary could not be created. A local text preview is available. "
          + userFacingAIError(error)
      }
    } catch { errorMessage = error.localizedDescription }
  }

  func askPDF(_ rawQuestion: String) async {
    let question = rawQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
    guard requestPremiumAccessIfNeeded() else { return }
    guard !isBusy, let document = pdf, !question.isEmpty else { return }
    let message = ChatMessage(role: "user", text: question)
    pdf?.questions.append(message)
    await requestPDFReply(document: document, message: message)
  }

  func retryPDF() async {
    guard requestPremiumAccessIfNeeded() else { return }
    guard !isBusy, let document = pdf, let failure = pdfFailure,
      failure.threadID == document.id, let message = document.questions.last,
      message.id == failure.messageID
    else { return }
    await requestPDFReply(document: document, message: message)
  }

  private func requestPDFReply(document: PDFRecord, message: ChatMessage) async {
    isBusy = true
    pdfFailure = nil
    defer { isBusy = false }
    do {
      let response = try await AIService.call(
        kind: "pdfQuestion", prompt: message.text,
        context: DocumentContent.context(document.text, name: document.name))
      recordUsage(response)
      aiStatus = "Ready"
      guard pdf?.id == document.id, pdf?.questions.last?.id == message.id else { return }
      pdf?.questions.append(ChatMessage(role: "assistant", text: response.text))
      recordToolRun()
    } catch {
      aiStatus = "Unavailable"
      guard pdf?.id == document.id else { return }
      pdfFailure = ChatFailure(
        threadID: document.id, messageID: message.id, message: userFacingAIError(error))
    }
  }

  func scanCoin(_ image: UIImage, back: UIImage? = nil, imageSide: String = "front") async {
    guard requestPremiumAccessIfNeeded() else { return }
    guard !isBusy else { return }
    showingSavedCoin = false
    coinImage = imageSide == "front" ? image : nil
    coinBackImage = imageSide == "back" ? image : back
    coinScanNotice = nil
    coinScanError = nil
    errorMessage = nil
    guard let data = Self.coinScanJPEG(image) else {
      coinScanError = AppError.invalidImage.localizedDescription
      return
    }
    isBusy = true
    defer { isBusy = false }
    do {
      let backData = back.flatMap(Self.coinScanJPEG)
      let firstOCR = (try? await OCRService.recognize(image)) ?? ""
      let secondOCR: String
      if let back {
        secondOCR = (try? await OCRService.recognize(back)) ?? ""
      } else {
        secondOCR = ""
      }
      let prompt = """
        Identify the real-world coin shown in the photo(s), from any country, era, or script. The first image was supplied as the \(imageSide) side; \(back == nil ? "only one side was supplied" : "the second image is the back side of the same coin"). Ignore app UI, hands, and background. Examine readable inscriptions, date, denomination, mint mark, portraits, coat of arms, motifs, and coin design. Translate non-English inscriptions when helpful. Use the following on-device OCR only as a hint; it may contain mistakes, so check it against the photos:
        First photo OCR: \(String(firstOCR.prefix(1200)))
        Second photo OCR: \(String(secondOCR.prefix(1200)))

        Identify the most likely exact coin type. If several issues look alike, state the uncertainty in notes and keep unconfirmed fields as "Unknown". A recognizable emblem or distinctive design may support an identification, but color alone cannot establish country or metal. For year, report a date only if visible; distinguish a commemorative date from a mint year. For weight, diameter, metal, composition, edge, and mint, give published typical specifications only if the exact issue is reliably identifiable; label them "Typical" or "Likely", never imply they were measured from the photo. For estimatedValue, give face value when known; collector value needs current sales evidence and condition, so say "Collector value unknown" unless there is reliable evidence. If the unseen side can be described from a confidently identified coin type, prefix that description with "Likely: " and say it was not photographed. Never claim to show an authentic photo of an unseen side. Set confidence to "High", "Medium", or "Low" with a short reason.

        Return one JSON object only, with string values for these keys: name,country,year,denomination,metal,composition,weight,diameter,shape,edge,mint,obverse,reverse,estimatedValue,about,notes,confidence. Use "Unknown" for genuinely unconfirmed details. Do not invent facts to fill fields.
        """
      let result = try await AIService.identifyCoin(
        prompt: prompt, image: data, secondImage: backData)
      recordUsage(result)
      let cleaned = result.text.replacingOccurrences(of: "```json", with: "").replacingOccurrences(
        of: "```", with: "")
      guard let parsed = try? JSONDecoder().decode(CoinResult.self, from: Data(cleaned.utf8)) else {
        throw AppError.invalidResponse
      }
      var identified = parsed
      if identified.name == "Unknown", identified.country != "Unknown",
        identified.denomination != "Unknown"
      {
        identified.name = "\(identified.country) \(identified.denomination) coin"
      }
      coin = identified
      aiStatus = "Ready"
      recordToolRun()
    } catch let error as AppError {
      aiStatus = "Unavailable"
      switch error {
      case .serviceUnavailable:
        coinScanError =
          "AI coin identification is unavailable. Check your connection and try again."
      case .invalidResponse:
        coinScanError =
          "AI returned an unreadable coin result. Please try again with a clearer photo."
      default:
        coinScanError = error.localizedDescription
      }
    } catch {
      aiStatus = "Unavailable"
      NSLog("Coin AI request failed: %@", String(reflecting: error))
      coinScanError = userFacingAIError(error)
    }
  }

  private static func coinScanJPEG(_ image: UIImage) -> Data? {
    let maxDimension: CGFloat = 1600
    let original = image.size
    guard original.width > 0, original.height > 0 else { return nil }
    let scale = min(1, maxDimension / max(original.width, original.height))
    let size = CGSize(width: original.width * scale, height: original.height * scale)
    let renderer = UIGraphicsImageRenderer(size: size)
    let orientedImage = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    return orientedImage.jpegData(compressionQuality: 0.82)
  }

  func saveCoin() {
    guard let coin, !savedCoins.contains(coin) else { return }
    savedCoins.insert(coin, at: 0)
    if let data = try? JSONEncoder().encode(savedCoins) {
      UserDefaults.standard.set(data, forKey: "lumina.coins.v1")
    }
  }

  func openSavedCoin(_ saved: CoinResult) {
    showingSavedCoin = true
    coin = saved
    coinImage = nil
    coinBackImage = nil
    coinScanNotice =
      "Saved identification details. Original photos are not stored in the collection."
  }

  func removeSavedCoin(_ saved: CoinResult) {
    savedCoins.removeAll { $0 == saved }
    if let data = try? JSONEncoder().encode(savedCoins) {
      UserDefaults.standard.set(data, forKey: "lumina.coins.v1")
    }
  }

  private func persist(_ thread: ChatThread) {
    threads.sort { $0.updatedAt > $1.updatedAt }
    persistLocal()
    syncThread(thread)
  }

  private func persistLocal() {
    guard savesHistory else { return }
    if let data = try? JSONEncoder().encode(threads) {
      UserDefaults.standard.set(data, forKey: localKey)
    }
  }

  private func syncThread(_ thread: ChatThread) {
    guard savesHistory else { return }
    guard let ref = cloudRef?.child(thread.id), let data = try? JSONEncoder().encode(thread),
      let object = try? JSONSerialization.jsonObject(with: data)
    else { return }
    ref.setValue(object) { [weak self] error, _ in
      if let error { NSLog("Firebase chat write failed: %@", String(reflecting: error)) }
      Task { @MainActor [weak self] in
        guard let self else { return }
        self.cloudWriteFailed = error != nil
        self.firebaseStatus = error == nil ? "Connected" : "Sync unavailable"
      }
    }
  }
}
