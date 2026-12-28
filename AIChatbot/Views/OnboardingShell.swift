import SwiftUI

struct OnboardingShell<Content: View>: View {
  let step: Int
  let title: String
  let subtitle: String
  let buttonTitle: String
  let action: () -> Void
  @ViewBuilder var content: Content

  var body: some View {
    ZStack {
      ScreenBackground()
      VStack(alignment: .leading, spacing: 0) {
        HStack(spacing: 18) {
          RobotAvatar(size: 58)
          Text(LocalizedStringKey(title)).font(.system(size: 38, weight: .bold)).foregroundColor(
            .appInk)
        }
        Text(LocalizedStringKey(subtitle)).font(.system(size: 15)).foregroundColor(.appMuted)
          .padding(.top, 8)
        VStack(spacing: 14) { content }.padding(.top, 34)
        Text("STEP \(step) OF 4").font(.system(size: 11, weight: .bold))
          .foregroundColor(.appMuted).padding(.top, 30)
        PrimaryButton(title: buttonTitle, action: action).padding(.top, 16)
        Spacer()
      }
      .frame(maxWidth: 820, alignment: .leading)
      .padding(.top, 80).padding(.horizontal, 60)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
  }
}
