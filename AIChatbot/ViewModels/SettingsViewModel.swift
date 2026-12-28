import Combine
import SwiftUI

@MainActor final class SettingsViewModel: ObservableObject {
  @Published var appearance = UserDefaults.standard.string(forKey: "lumina.appearance") ?? "System"
  @Published var language = UserDefaults.standard.string(forKey: "lumina.language") ?? "English"
  func save() {
    UserDefaults.standard.set(appearance, forKey: "lumina.appearance")
    UserDefaults.standard.set(language, forKey: "lumina.language")
  }
}
