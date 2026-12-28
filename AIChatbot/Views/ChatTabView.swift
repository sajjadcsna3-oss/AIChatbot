import SwiftUI

struct ChatTabView: View {
  @EnvironmentObject var chatVM: ChatViewModel
  var body: some View {
    VStack(spacing: 0) {
      if chatVM.messages.isEmpty { DashboardView() } else { ChatConversationView() }
      if let error = chatVM.lastError {
        HStack {
          Image(systemName: "exclamationmark.triangle.fill")
          Text(error)
          Spacer()
          Button("Retry") { chatVM.regenerate() }
        }
        .font(.system(size: 13)).foregroundColor(.red)
        .padding(.horizontal, 40)
      }
      ComposerBar().padding(.horizontal, 40).padding(.top, 8).padding(.bottom, 24)
    }
  }
}
