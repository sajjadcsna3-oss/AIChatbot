import SwiftUI

struct ChatConversationView: View {
  @EnvironmentObject var chatVM: ChatViewModel
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      TabHeader(
        icon: "ellipsis.bubble.fill", title: "Chat",
        subtitle: "Ask anything, get instant answers."
      )
      .padding(.horizontal, 40).padding(.top, 36).padding(.bottom, 16)
      ScrollViewReader { proxy in
        ScrollView {
          VStack(spacing: 22) {
            ForEach(chatVM.messages) { msg in
              if msg.isUser {
                UserBubble(text: msg.text).id(msg.id)
              } else {
                AssistantBubble(
                  text: msg.text,
                  isLast: msg.id == chatVM.messages.last?.id
                ).id(msg.id)
              }
            }
            if chatVM.isSending { ThinkingRow().id("thinking") }
          }
          .padding(.horizontal, 40).padding(.vertical, 10)
        }
        .onChange(of: chatVM.messages.count) { _, _ in
          if let last = chatVM.messages.last {
            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
          }
        }
        .onChange(of: chatVM.isSending) { _, sending in
          if sending { withAnimation { proxy.scrollTo("thinking", anchor: .bottom) } }
        }
      }
    }
  }
}
