import AppKit
import SwiftUI

extension Color {
  static let appInk = Color.primary
  static let appMuted = Color.secondary
  static let appPurple = Color(red: 0.36, green: 0.27, blue: 0.93)
  static let appPurpleLight = Color(red: 0.57, green: 0.46, blue: 0.98)
  static let appPurpleSoft = Color(
    nsColor: NSColor(name: nil) { appearance in
      appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        ? NSColor(red: 0.17, green: 0.15, blue: 0.28, alpha: 1)
        : NSColor(red: 0.91, green: 0.90, blue: 0.99, alpha: 1)
    })
  static let appBackground = Color(nsColor: .windowBackgroundColor)
  static let appSurface = Color(nsColor: .controlBackgroundColor)
  static let appGreen = Color(red: 0.10, green: 0.62, blue: 0.30)
  static let appIndigo = Color(red: 0.31, green: 0.27, blue: 0.90)
}

enum AppTheme {
  static let mainGradient = LinearGradient(
    colors: [Color.appPurple, Color.appPurpleLight],
    startPoint: .leading, endPoint: .trailing
  )
  static let heroGradient = LinearGradient(
    colors: [
      Color(red: 0.19, green: 0.17, blue: 0.62),
      Color.appPurple,
      Color(red: 0.70, green: 0.46, blue: 0.98),
    ],
    startPoint: .leading, endPoint: .trailing
  )
}
