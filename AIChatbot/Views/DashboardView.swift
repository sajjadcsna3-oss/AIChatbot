import SwiftUI

struct DashboardView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var chatVM: ChatViewModel
  @EnvironmentObject var historyVM: HistoryViewModel

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        header
        hero
        stats
        prompts
      }
      .padding(.horizontal, 40).padding(.top, 40).padding(.bottom, 16)
    }
  }

  private var header: some View {
    HStack(alignment: .top) {
      VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 8) {
          Image(systemName: "calendar")
          Text("\(state.dateText)  •  \(state.localizedDayPart), \(state.userName)")
        }
        .font(.system(size: 14)).foregroundColor(.appMuted)
        HStack(spacing: 0) {
          Text(LocalizedStringKey(state.greetingKey)).foregroundColor(.appInk)
          Text(state.userName).foregroundColor(.appPurple)
          Text(" 👋")
        }
        .font(.system(size: 38, weight: .bold))
        Text("Ask a question, scan a coin, or read a PDF.")
          .font(.system(size: 16)).foregroundColor(.appMuted)
      }
      Spacer()
      Button {
        chatVM.newChat()
      } label: {
        HStack(spacing: 8) {
          Image(systemName: "plus")
          Text("New chat")
        }
        .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
        .frame(width: 190, height: 50).background(AppTheme.mainGradient).clipShape(Capsule())
        .shadow(color: Color.appPurple.opacity(0.3), radius: 10, y: 5)
      }
      .buttonStyle(.plain)
    }
  }

  private var hero: some View {
    HStack(spacing: 22) {
      Image(systemName: "sparkles").font(.system(size: 30)).foregroundColor(.white)
        .frame(width: 84, height: 84).background(Color.white.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
      VStack(alignment: .leading, spacing: 6) {
        Text("CHATGPT-4o MINI").font(.system(size: 13)).foregroundColor(Color.white.opacity(0.85))
        Text("How can I help you today?").font(.system(size: 30, weight: .bold)).foregroundColor(
          .white)
        Text("Get answers, scan tools, and more...").font(.system(size: 15))
          .foregroundColor(Color.white.opacity(0.9))
      }
      Spacer()
      RobotAvatar(size: 120)
    }
    .padding(.horizontal, 34).frame(height: 190)
    .background(AppTheme.heroGradient)
    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    .shadow(color: Color.appPurple.opacity(0.25), radius: 18, y: 10)
  }

  private var stats: some View {
    ViewThatFits {
      HStack(spacing: 16) {
        StatCard(
          icon: "bubble.left.and.bubble.right.fill", tint: .appPurple, title: "TOTAL CHATS",
          value: "\(state.totalChats)", note: "All time", bars: [0.4, 0.55, 0.75])
        StatCard(
          icon: "circle.stack.fill", tint: .orange, title: "TOKENS USED",
          value: state.tokensText, note: "Reported by the API",
          bars: [0.35, 0.55, 0.8])
        StatCard(
          icon: "wrench.and.screwdriver.fill", tint: .blue, title: "TOOLS RUN",
          value: "\(state.toolsRun)", note: "Scans & summaries", bars: [0.4, 0.7, 1.0])
        StatCard(
          icon: "clock.arrow.circlepath", tint: .green, title: "SAVED ITEMS",
          value: "\(historyVM.savedChats.count)", note: "Chats and results", bars: [0.3, 0.55, 0.9])
      }
      LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
        StatCard(
          icon: "bubble.left.and.bubble.right.fill", tint: .appPurple, title: "TOTAL CHATS",
          value: "\(state.totalChats)", note: "All time", bars: [0.4, 0.55, 0.75])
        StatCard(
          icon: "circle.stack.fill", tint: .orange, title: "TOKENS USED",
          value: state.tokensText, note: "Reported by the API", bars: [0.35, 0.55, 0.8])
        StatCard(
          icon: "wrench.and.screwdriver.fill", tint: .blue, title: "TOOLS RUN",
          value: "\(state.toolsRun)", note: "Scans & summaries", bars: [0.4, 0.7, 1.0])
        StatCard(
          icon: "clock.arrow.circlepath", tint: .green, title: "SAVED ITEMS",
          value: "\(historyVM.savedChats.count)", note: "Chats and results", bars: [0.3, 0.55, 0.9])
      }
    }
  }

  private var prompts: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 8) {
        Image(systemName: "bolt.fill").foregroundColor(.orange)
        Text("Suggested Prompts").font(.system(size: 18, weight: .semibold)).foregroundColor(
          .appInk)
      }
      HStack(spacing: 18) {
        PromptChip(icon: "square.and.pencil", text: "Summarize my meeting notes") {
          state.activeTool = .summarizer
          state.menu = .tools
        }
        PromptChip(icon: "questionmark.circle.fill", text: "What is this coin worth?") {
          state.menu = .coinScanner
        }
        PromptChip(icon: "doc.text", text: "Summarize a PDF for me") {
          state.menu = .pdfScanner
        }
      }
    }
  }
}
