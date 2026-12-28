import Combine
import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
  @Published var showSubscription = false
  @Published var apiStatus = "Checking..."
  @Published var isCheckingAPI = false
  @Published var lastCheckedAt: Date?

  func checkAPIStatus() {
    guard !isCheckingAPI else { return }
    isCheckingAPI = true
    apiStatus = "Checking..."
    Task {
      do {
        try await AIProxyService.checkStatus()
        apiStatus = "Connected"
      } catch {
        apiStatus = error.localizedDescription
      }
      lastCheckedAt = Date()
      isCheckingAPI = false
    }
  }
}
