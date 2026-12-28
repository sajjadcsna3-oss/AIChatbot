import SwiftUI

struct WelcomeView: View {
  let onContinue: () -> Void
  var body: some View {
    ZStack {
      ScreenBackground()
      VStack(alignment: .leading, spacing: 0) {
        HStack {
          VStack(alignment: .leading, spacing: 12) {
            Text("YOUR AI ASSISTANT").font(.system(size: 12, weight: .bold))
              .foregroundColor(Color.white.opacity(0.8))
            Text("Ask anything.\nScan anything.").font(.system(size: 44, weight: .bold))
              .foregroundColor(.white)
            Text("Chat with AI, scan a coin, or read a PDF — all in one Mac app.")
              .font(.system(size: 14)).foregroundColor(Color.white.opacity(0.9))
          }
          Spacer()
          RobotAvatar(size: 150)
        }
        .padding(44).frame(height: 300)
        .background(AppTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: Color.appPurple.opacity(0.25), radius: 20, y: 10)
        Text("STEP 1 OF 4").font(.system(size: 11, weight: .bold))
          .foregroundColor(.appMuted).padding(.top, 40)
        PrimaryButton(title: "Get started", action: onContinue).padding(.top, 16)
        Spacer()
      }
      .frame(maxWidth: 900, alignment: .leading)
      .padding(.top, 70).padding(.horizontal, 60)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
  }
}
