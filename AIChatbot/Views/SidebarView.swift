import SwiftUI

struct SidebarView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var settingsVM: SettingsViewModel
  var body: some View {
    VStack(spacing: 0) {
      RobotAvatar(size: 76).padding(.top, 52)
        .shadow(color: Color.appPurple.opacity(0.3), radius: 12, y: 6)
      Text("AI CHATBOT: Ask AI BOT").font(.system(size: 19, weight: .heavy))
        .foregroundColor(.appInk).padding(.top, 12)
      Text("Your AI Assistant").font(.system(size: 13)).foregroundColor(.appMuted)
      VStack(spacing: 8) {
        ForEach(AppMenu.allCases) { item in
          SidebarRow(item: item, selected: state.menu == item) {
            settingsVM.showSubscription = false
            state.menu = item
          }
        }
      }
      .padding(.top, 34).padding(.horizontal, 16)
      Spacer()
      VStack(spacing: 8) {
        Text("Plans and billing").font(.system(size: 15, weight: .bold)).foregroundColor(.appInk)
        Text("See available account options.")
          .font(.system(size: 12)).foregroundColor(.appMuted).multilineTextAlignment(.center)
        PrimaryButton(title: "View plans  →", width: 190) {
          settingsVM.showSubscription = true
          state.menu = .settings
        }
        .scaleEffect(0.9).padding(.top, 6)
      }
      .padding(16).frame(maxWidth: .infinity).appCard()
      .padding(.horizontal, 16).padding(.bottom, 22)
    }
    .frame(width: 270).frame(maxHeight: .infinity)
    .background(Color.appSurface.opacity(0.55))
  }
}
