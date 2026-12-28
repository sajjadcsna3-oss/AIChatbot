import SwiftUI
import UIKit

struct ShareFile: Identifiable {
  let id = UUID()
  let url: URL
}

struct ShareSheet: UIViewControllerRepresentable {
  let items: [Any]
  func makeUIViewController(context: Context) -> UIActivityViewController {
    UIActivityViewController(activityItems: items, applicationActivities: nil)
  }
  func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

struct ChatHome: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  let navigate: (Route) -> Void
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Chat")
      ScrollView {
        VStack(alignment: .leading, spacing: horizontalSizeClass == .regular ? 20 : 14) {
          HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
              Text(Date.now.formatted(date: .abbreviated, time: .omitted)).font(.system(size: 13))
                .foregroundStyle(Brand.muted)
              Text(
                horizontalSizeClass == .regular
                  ? "\(store.dayPart), \(store.userName)" : "\(store.dayPart),\n\(store.userName)"
              )
              .font(.system(size: horizontalSizeClass == .regular ? 38 : 31, weight: .bold))
              .minimumScaleFactor(0.78).lineLimit(horizontalSizeClass == .regular ? 1 : 2)
              .foregroundStyle(Brand.text)
              Text("Ask a question, scan a coin, or read a PDF.").font(.system(size: 14))
                .foregroundStyle(Brand.muted)
            }
            Spacer(minLength: 0)
            Button {
              store.newThread()
              navigate(.chat)
            } label: {
              Label("New", systemImage: "plus").font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14).frame(height: 42).background(
                  Brand.gradient, in: Capsule())
            }
            .buttonStyle(.plain)
          }
          GeometryReader { geometry in
            let compact = geometry.size.width < 420
            HStack(spacing: 12) {
              VStack(alignment: .leading, spacing: compact ? 10 : 14) {
                Text("✦  AI ASSISTANT").font(.system(size: 12, weight: .bold)).tracking(1)
                Text("How can I help you today?").font(
                  .system(
                    size: compact ? 22 : (horizontalSizeClass == .regular ? 32 : 26), weight: .bold)
                ).fixedSize(horizontal: false, vertical: true)
                Text("Get answers, scan tools, analyze coins, and read PDF docs.").font(
                  .system(size: 14)
                ).fixedSize(horizontal: false, vertical: true)
              }.foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
              Image("MascotHero").resizable().scaledToFit()
                .frame(
                  width: compact ? 82 : (horizontalSizeClass == .regular ? 150 : 105),
                  height: compact ? 112 : (horizontalSizeClass == .regular ? 170 : 135)
                )
                .accessibilityHidden(true)
            }
            .padding(horizontalSizeClass == .regular ? 24 : 16)
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .leading)
            .background(Brand.gradient, in: RoundedRectangle(cornerRadius: 29))
            .shadow(color: Brand.purple.opacity(0.2), radius: 17, y: 9)
          }
          .frame(height: horizontalSizeClass == .regular ? 206 : 172)
          if horizontalSizeClass == .regular { Spacer(minLength: 0) }
        }
        .padding(.horizontal, horizontalSizeClass == .regular ? 32 : 18)
        .padding(.top, horizontalSizeClass == .regular ? 22 : 14)
        .padding(.bottom, 8)
        .frame(maxWidth: horizontalSizeClass == .regular ? 1120 : .infinity)
        .frame(maxWidth: .infinity)
      }
    }
  }
}

struct ChatConversation: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  @State private var share: ShareFile?
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "AI Chatbot", back: { dismiss() })
      HStack(spacing: 12) {
        ZStack {
          Circle().fill(Brand.lavender).frame(width: 42, height: 42)
          Image(systemName: "sparkles").font(.system(size: 18, weight: .semibold)).foregroundStyle(
            Brand.purple)
        }
        VStack(alignment: .leading, spacing: 4) {
          Text("AI Assistant").font(.subheadline.bold()).foregroundStyle(Brand.text)
          HStack(spacing: 5) {
            Circle().fill(store.aiStatus == "Ready" ? Color.green : Color.orange).frame(
              width: 7, height: 7)
            Text("Gemini • \(store.aiStatus)").font(.caption).foregroundStyle(Brand.muted)
          }
        }
        Spacer(minLength: 8)
        VStack(alignment: .trailing, spacing: 4) {
          Label("\(store.tokensUsed.formatted()) tokens", systemImage: "bolt.fill")
            .font(.caption.weight(.semibold)).foregroundStyle(Brand.purple)
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(Brand.lavender, in: Capsule())
          Text("\(store.activeThread?.messages.count ?? 0) messages")
            .font(.caption2).foregroundStyle(Brand.muted)
        }
      }
      .padding(.horizontal, 16).padding(.vertical, 12)
      ScrollViewReader { scroll in
        ScrollView {
          VStack(alignment: .leading, spacing: 15) {
            if let thread = store.activeThread, !thread.messages.isEmpty {
              ForEach(thread.messages) { item in
                HStack {
                  if item.role == "user" { Spacer(minLength: 50) }
                  VStack(alignment: .leading, spacing: 8) {
                    if item.role == "assistant" {
                      Label("Assistant", systemImage: "sparkles").font(.caption.bold())
                        .foregroundStyle(Brand.purple)
                    }
                    if let file = item.attachment {
                      Label(file.name, systemImage: "doc.text").font(.caption.bold())
                      if let notice = file.notice { Text(notice).font(.caption2) }
                    }
                    messageText(item).font(.system(size: 15)).textSelection(.enabled)
                      .foregroundStyle(item.role == "user" ? .white : Brand.text)
                    Text(item.date.formatted(date: .omitted, time: .shortened)).font(.caption2)
                      .foregroundStyle(item.role == "user" ? .white.opacity(0.75) : Brand.muted)
                  }.padding(15).background(
                    item.role == "user" ? Brand.purple : .white,
                    in: RoundedRectangle(cornerRadius: 18))
                  if item.role != "user" { Spacer(minLength: 50) }
                }
              }
            } else {
              EmptyState(
                icon: "ChatIcon", title: "Start a conversation",
                detail: "Ask anything, or choose a suggested prompt from Chat Home.")
            }
            if store.sendingChatThreadID == store.activeThreadID, store.isChatSending {
              ProgressView(store.chatProgress).frame(maxWidth: .infinity).padding()
            }
            if let failure = store.chatFailure, failure.threadID == store.activeThreadID {
              VStack(alignment: .leading, spacing: 10) {
                Text(failure.message).font(.subheadline).foregroundStyle(Brand.muted)
                Button {
                  Task { await store.retryChat() }
                } label: {
                  Label("Retry", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .disabled(store.isBusy || store.isChatSending)
              }
              .padding(14)
              .frame(maxWidth: .infinity, alignment: .leading)
              .background(.white, in: RoundedRectangle(cornerRadius: 16))
            }
            Color.clear.frame(height: 1).id("chatBottom")
          }.padding(18)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear { scroll.scrollTo("chatBottom", anchor: .bottom) }
        .onChange(of: store.activeThread?.messages.count) { _, _ in
          withAnimation { scroll.scrollTo("chatBottom", anchor: .bottom) }
        }
        .onChange(of: store.sendingChatThreadID) { _, _ in
          withAnimation { scroll.scrollTo("chatBottom", anchor: .bottom) }
        }
      }
      VStack(spacing: 0) {
        if let thread = store.activeThread, !thread.messages.isEmpty {
          Button {
            let transcript = thread.messages.map { "\($0.role.capitalized): \($0.text)" }.joined(
              separator: "\n\n")
            if let url = store.exportPDF(transcript, title: thread.title) {
              share = ShareFile(url: url)
            }
          } label: {
            Label("Export to PDF", systemImage: "square.and.arrow.up").font(.caption.bold())
          }
          .padding(.bottom, 8)
        }
      }.frame(maxWidth: 900).frame(maxWidth: .infinity).background(Brand.background)
    }
    .background(Brand.background)
    .sheet(item: $share) { ShareSheet(items: [$0.url]) }
  }

  private func messageText(_ item: ChatMessage) -> Text {
    item.role == "assistant" ? Text(LocalizedStringKey(item.text)) : Text(item.text)
  }
}

struct HistoryView: View {
  @EnvironmentObject private var store: AppStore
  @Environment(\.dismiss) private var dismiss
  let navigate: (Route) -> Void
  @State private var search = ""
  @State private var share: ShareFile?
  @State private var confirmClear = false
  private var filtered: [ChatThread] {
    store.threads.filter {
      search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)
        || $0.messages.contains(where: { $0.text.localizedCaseInsensitiveContains(search) })
    }
  }
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Saved Chats", back: { dismiss() })
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          Text("View & manage previous conversations").foregroundStyle(Brand.muted)
          HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Brand.muted)
            TextField("Search saved chats...", text: $search)
          }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 14))
          SectionTitle(
            title: "Pinned & Saved", trailing: "\(filtered.filter(\.pinned).count) items")
          if filtered.isEmpty {
            EmptyState(
              icon: "HistoryIcon", title: "No saved chats",
              detail: "Your conversations will appear here.")
          }
          ForEach(filtered.sorted { $0.pinned && !$1.pinned }) { thread in
            Button {
              store.openThread(thread.id)
              navigate(.chat)
            } label: {
              HStack(spacing: 12) {
                AssetIcon(name: "ChatIcon")
                VStack(alignment: .leading, spacing: 5) {
                  Text(thread.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(
                    Brand.text
                  ).lineLimit(1)
                  Text(
                    "\(thread.messages.count) messages • \(thread.updatedAt.formatted(date: .abbreviated, time: .omitted))"
                  ).font(.caption).foregroundStyle(Brand.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Brand.muted)
              }.padding(16).background(.white, in: RoundedRectangle(cornerRadius: 18))
            }
            .buttonStyle(.plain)
            .contextMenu {
              Button(thread.pinned ? "Unpin" : "Pin") { store.togglePin(thread.id) }
              Button("Delete", role: .destructive) { store.deleteThread(thread.id) }
            }
          }
          PrimaryButton(title: "Export all as PDF", icon: "ExportIcon") {
            let text = filtered.map { thread in
              thread.title + "\n"
                + thread.messages.map { "\($0.role): \($0.text)" }.joined(separator: "\n")
            }.joined(separator: "\n\n")
            if let url = store.exportPDF(text, title: "Saved Chats") { share = ShareFile(url: url) }
          }.disabled(filtered.isEmpty)
          Button("Clear chat history", role: .destructive) { confirmClear = true }
            .font(.subheadline).frame(maxWidth: .infinity).padding()
        }.padding(20)
      }
    }.background(Brand.background)
      .sheet(item: $share) { ShareSheet(items: [$0.url]) }
      .confirmationDialog("Delete all saved chats?", isPresented: $confirmClear) {
        Button("Delete all chats", role: .destructive) { store.clearHistory() }
      }
  }
}
