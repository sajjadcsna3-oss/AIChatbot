import SwiftUI

struct SplashView: View {
  @EnvironmentObject var state: AppState
  @State private var progress: CGFloat = 0
  @State private var status = "Starting up..."

  var body: some View {
    ZStack {
      ScreenBackground()
      VStack(spacing: 0) {
        Spacer()
        RobotAvatar(size: 96)
          .shadow(color: Color.appPurple.opacity(0.35), radius: 18, y: 8)
        Text("AI CHATBOT: Ask AI BOT").font(.system(size: 46, weight: .bold))
          .foregroundColor(.appInk).padding(.top, 30)
        Text("MAC APP  •  CHATGPT API").font(.system(size: 12, weight: .semibold))
          .tracking(0.5).foregroundColor(.appMuted).padding(.top, 6)
        GeometryReader { geo in
          ZStack(alignment: .leading) {
            Capsule().fill(Color.appPurpleSoft)
            Capsule().fill(AppTheme.mainGradient).frame(width: geo.size.width * progress)
          }
        }
        .frame(width: 230, height: 7).padding(.top, 34)
        Text(status).font(.system(size: 12)).foregroundColor(.appMuted).padding(.top, 14)
        Spacer()
        Text("Chat  •  Coin Scanner  •  PDF Scanner")
          .font(.system(size: 11, weight: .semibold)).foregroundColor(.appInk).padding(.bottom, 28)
      }
    }
    .task { await runLoading() }
  }

  private func runLoading() async {
    let steps: [(CGFloat, String)] = [
      (0.3, "Starting up..."),
      (0.7, "Preparing your workspace..."),
      (1.0, "Ready"),
    ]
    for (value, text) in steps {
      status = text
      withAnimation(.easeInOut(duration: 0.6)) { progress = value }
      try? await Task.sleep(nanoseconds: 800_000_000)
    }
    state.phase = state.hasOnboarded ? .main : .onboarding
  }
}
