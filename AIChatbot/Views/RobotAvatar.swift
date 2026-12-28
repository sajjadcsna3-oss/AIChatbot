import SwiftUI

struct RobotAvatar: View {
  var size: CGFloat = 80

  var body: some View {
    Image("RobotMark")
      .resizable()
      .interpolation(.high)
      .aspectRatio(contentMode: .fit)
      .frame(width: size, height: size)
      .clipShape(RoundedRectangle(cornerRadius: size * 0.23, style: .continuous))
      .accessibilityLabel("AI CHATBOT: Ask AI BOT")
  }
}
