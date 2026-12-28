import Combine
import SwiftUI

extension Notification.Name {
  static let apiUsageRecorded = Notification.Name("apiUsageRecorded")
}
enum AppPhase { case splash, onboarding, main }

enum AppMenu: String, CaseIterable, Identifiable {
  case chat = "Chat"
  case tools = "Tools"
  case coinScanner = "Coin Scanner"
  case pdfScanner = "PDF Scanner"
  case history = "History"
  case settings = "Settings"

  var id: String { rawValue }

  var icon: String {
    switch self {
    case .chat: return "bubble.left.and.bubble.right.fill"
    case .tools: return "wrench.and.screwdriver.fill"
    case .coinScanner: return "circle.stack.fill"
    case .pdfScanner: return "doc.text.fill"
    case .history: return "clock.arrow.circlepath"
    case .settings: return "gearshape.fill"
    }
  }

  var assetName: String {
    switch self {
    case .chat: return "ChatIcon"
    case .tools: return "ToolsIcon"
    case .coinScanner: return "CoinIcon"
    case .pdfScanner: return "PdfIcon"
    case .history: return "HistoryIcon"
    case .settings: return "SettingsIcon"
    }
  }
}

@MainActor
final class AppState: ObservableObject {
  /// Shared tools
  static let configurableTools = ToolKind.allCases

  static var toolTitles: [String] {
    configurableTools.map { "\($0.title) — \($0.subtitle)" }
  }

  private let store = UserDefaults.standard
  private var usageObserver: AnyCancellable?

  @Published var phase: AppPhase = .splash
  @Published var menu: AppMenu = .chat
  @Published var activeTool: ToolKind?
  @Published var chosenNeed = 0
  @Published var enabledTools = Array(repeating: true, count: ToolKind.allCases.count) {
    didSet { store.set(enabledTools, forKey: "app_enabledTools") }
  }

  @Published var userName = "Friend" { didSet { store.set(userName, forKey: "app_name") } }
  @Published var totalChats = 0 { didSet { store.set(totalChats, forKey: "app_chats") } }
  @Published var tokensUsed = 0 { didSet { store.set(tokensUsed, forKey: "app_tokensActual") } }
  @Published var apiCalls = 0 { didSet { store.set(apiCalls, forKey: "app_callsActual") } }
  @Published var toolsRun = 0 { didSet { store.set(toolsRun, forKey: "app_tools") } }

  @Published var saveHistory = true { didSet { store.set(saveHistory, forKey: "app_saveHistory") } }
  @Published var voiceInputEnabled = true {
    didSet { store.set(voiceInputEnabled, forKey: "app_voiceInput") }
  }
  @Published var notificationsEnabled = false {
    didSet { store.set(notificationsEnabled, forKey: "app_notifications") }
  }
  @Published var morningReminderEnabled = false {
    didSet { store.set(morningReminderEnabled, forKey: "app_morningReminder") }
  }
  @Published private(set) var isRequestingNotifications = false
  @Published var language = "English" { didSet { store.set(language, forKey: "app_language") } }
  @Published var appearance = "Light" { didSet { store.set(appearance, forKey: "app_appearance") } }

  var appLanguage: AppLanguage { AppLocalization.language(for: language) }
  var appLocale: Locale { appLanguage.locale }

  var hasOnboarded: Bool {
    get { store.bool(forKey: "app_onboarded") }
    set { store.set(newValue, forKey: "app_onboarded") }
  }

  init() {
    userName = store.string(forKey: "app_name") ?? "Friend"
    totalChats = store.integer(forKey: "app_chats")
    tokensUsed = store.integer(forKey: "app_tokensActual")
    apiCalls = store.integer(forKey: "app_callsActual")
    toolsRun = store.integer(forKey: "app_tools")
    let storedTools = store.array(forKey: "app_enabledTools") as? [Bool] ?? []
    if storedTools.count == ToolKind.allCases.count {
      enabledTools = storedTools
    } else {
      // Preference migration
      enabledTools = ToolKind.allCases.indices.map { index in
        storedTools.indices.contains(index) ? storedTools[index] : true
      }
    }
    saveHistory = store.object(forKey: "app_saveHistory") as? Bool ?? true
    voiceInputEnabled = store.object(forKey: "app_voiceInput") as? Bool ?? true
    notificationsEnabled = store.object(forKey: "app_notifications") as? Bool ?? false
    morningReminderEnabled = store.bool(forKey: "app_morningReminder")
    language = store.string(forKey: "app_language") ?? "English"
    appearance = store.string(forKey: "app_appearance") ?? "Light"
    NotificationService.updateMorningReminder(
      enabled: notificationsEnabled && morningReminderEnabled)
    usageObserver = NotificationCenter.default.publisher(for: .apiUsageRecorded)
      .sink { [weak self] notification in
        Task { @MainActor in
          self?.apiCalls += 1
          self?.tokensUsed += notification.userInfo?["tokens"] as? Int ?? 0
        }
      }
  }

  var dayPart: String {
    let h = Calendar.current.component(.hour, from: Date())
    return h < 12 ? "Morning" : (h < 17 ? "Afternoon" : "Evening")
  }

  var dayPartKey: String { dayPart }
  var localizedDayPart: String {
    AppLocalization.localizedString(dayPartKey, locale: appLocale)
  }

  var greetingKey: String { "Good \(dayPart.lowercased()), " }

  var dateText: String {
    let f = DateFormatter()
    f.locale = appLocale
    f.dateFormat = "EEE, d MMM"
    return f.string(from: Date())
  }

  var tokensText: String {
    tokensUsed >= 1000
      ? String(format: "%.1fK", Double(tokensUsed) / 1000)
      : "\(tokensUsed)"
  }

  var apiUsageText: String { "\(apiCalls)" }

  func finishOnboarding() {
    hasOnboarded = true
    switch chosenNeed {
    case 1: menu = .coinScanner
    case 2: menu = .pdfScanner
    case 3: menu = .tools
    default: menu = .chat
    }
    phase = .main
  }

  func setNotifications(_ enabled: Bool) {
    guard !isRequestingNotifications else { return }
    if enabled {
      isRequestingNotifications = true
      Task {
        let granted = await NotificationService.requestPermission()
        isRequestingNotifications = false
        notificationsEnabled = granted
        if !granted {
          morningReminderEnabled = false
        }
        NotificationService.updateMorningReminder(
          enabled: notificationsEnabled && morningReminderEnabled)
      }
    } else {
      notificationsEnabled = false
      morningReminderEnabled = false
      NotificationService.updateMorningReminder(enabled: false)
    }
  }

  func setMorningReminder(_ enabled: Bool) {
    guard !isRequestingNotifications else { return }
    morningReminderEnabled = enabled
    if enabled && !notificationsEnabled {
      setNotifications(true)
    } else {
      NotificationService.updateMorningReminder(enabled: enabled && notificationsEnabled)
    }
  }

  func refreshNotificationStatus() async {
    let granted = await NotificationService.permissionGranted()
    guard !granted else { return }
    notificationsEnabled = false
    morningReminderEnabled = false
    NotificationService.updateMorningReminder(enabled: false)
  }

  func isToolEnabled(_ tool: ToolKind) -> Bool {
    guard let index = ToolKind.allCases.firstIndex(of: tool), enabledTools.indices.contains(index)
    else {
      return true
    }
    return enabledTools[index]
  }

  func setToolEnabled(_ tool: ToolKind, enabled: Bool) {
    guard let index = ToolKind.allCases.firstIndex(of: tool), enabledTools.indices.contains(index)
    else { return }
    enabledTools[index] = enabled
  }
}
