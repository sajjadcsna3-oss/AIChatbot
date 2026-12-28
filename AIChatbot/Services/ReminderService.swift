import Foundation
import UserNotifications

enum ReminderService {
  private static let identifier = "lumina.morning.reminder"

  static func update(enabled: Bool) async {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [identifier])
    guard enabled else { return }
    let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    guard granted else { return }
    let content = UNMutableNotificationContent()
    content.title = "Good morning from Lumina"
    content.body = "Ask a question or pick up where you left off."
    content.sound = .default
    let trigger = UNCalendarNotificationTrigger(
      dateMatching: DateComponents(hour: 9, minute: 0), repeats: true)
    try? await center.add(
      UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
  }
}
