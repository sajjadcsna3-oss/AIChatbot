import SwiftUI

struct MainShell: View {
  @EnvironmentObject private var store: AppStore
  @EnvironmentObject private var subscription: SubscriptionStore
  @AppStorage("lumina.startTab") private var savedStartTab = AppTab.chat.rawValue
  @State private var selected: AppTab = .chat
  @State private var path: [Route] = []
  @State private var draft = ""
  @State private var pendingPremiumPrompt: String?
  @State private var pendingPremiumAttachment: ChatAttachment?
  @Namespace private var tabSelection
  var body: some View {
    VStack(spacing: 0) {
      NavigationStack(path: $path) {
        VStack(spacing: 0) {
          Group {
            switch selected {
            case .chat: ChatHome { path.append($0) }
            case .tools: ToolsHub { navigate($0) }
            case .coin: CoinScanner { path.append($0) }
            case .pdf: PDFScanner { path.append($0) }
            case .settings: SettingsView { path.append($0) }
            }
          }
          .modifier(DeviceAdaptiveContentWidth())
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
          .animation(.easeInOut(duration: 0.24), value: selected)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Brand.background)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Route.self) { route in
          Group {
            switch route {
            case .chat: ChatConversation()
            case .history: HistoryView { path.append($0) }
            case .usage: UsageActivityView()
            case .coinDetails: CoinDetailsView()
            case .coinCollection: SavedCoinsView { path.append($0) }
            case .pdfQuestions: PDFQuestionsView()
            case .pro: ProView()
            case .tool(let kind):
              if kind == .pdfConverter { PDFConverterView() } else { TextToolView(kind: kind) }
            }
          }
          .modifier(DeviceAdaptiveContentWidth())
          .toolbar(.hidden, for: .navigationBar)
        }
      }
      VStack(spacing: 0) {
        if path.last == .chat || (selected == .chat && path.isEmpty) {
          ChatComposer(
            text: $draft, placeholder: "Message AI Assistant...",
            isSending: store.isBusy || store.isChatSending
          ) { prompt, attachment in
            sendDraft(prompt, attachment: attachment)
          }
          .frame(maxWidth: 900)
          .frame(maxWidth: .infinity)
        }
        tabBar
      }
    }
    .background(Brand.background)
    .transaction { transaction in transaction.disablesAnimations = true }
    .onAppear { selected = AppTab(rawValue: savedStartTab) ?? .chat }
    .onChange(of: store.premiumAccessRequired) { _, required in
      guard required else { return }
      store.clearPremiumAccessRequest()
      if path.last != .pro { path.append(.pro) }
    }
    .onChange(of: subscription.hasPro) { _, isPremium in
      guard isPremium else { return }
      store.clearPremiumAccessRequest()
      if let prompt = pendingPremiumPrompt {
        if path.last == .pro { path.removeLast() }
        let attachment = pendingPremiumAttachment
        pendingPremiumPrompt = nil
        pendingPremiumAttachment = nil
        if path.last != .chat { path.append(.chat) }
        Task { await store.sendChat(prompt, attachment: attachment) }
      }
    }
    .onChange(of: path.last) { oldRoute, newRoute in
      if oldRoute == .pro && newRoute != .pro && !subscription.hasPro {
        pendingPremiumPrompt = nil
        pendingPremiumAttachment = nil
      }
    }
  }
  private func navigate(_ route: Route) {
    switch route {
    case .tool(.coin): selected = .coin
    case .tool(.pdf): selected = .pdf
    default: path.append(route)
    }
  }
  private func sendDraft(_ rawPrompt: String, attachment: ChatAttachment?) {
    let prompt = rawPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !prompt.isEmpty, !store.isBusy, !store.isChatSending else { return }
    guard store.requestPremiumAccessIfNeeded() else {
      pendingPremiumPrompt = prompt
      pendingPremiumAttachment = attachment
      return
    }
    draft = ""
    if path.last != .chat { path.append(.chat) }
    Task { await store.sendChat(prompt, attachment: attachment) }
  }
  private var tabBar: some View {
    HStack {
      ForEach(AppTab.allCases) { tab in
        Button {
          withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
            path.removeAll()
            selected = tab
          }
        } label: {
          ZStack {
            if selected == tab {
              RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Brand.gradient)
                .matchedGeometryEffect(id: "bottomTabSelection", in: tabSelection)
            }
            VStack(spacing: 4) {
              Image(tab.assetName)
                .resizable()
                .renderingMode(selected == tab ? .template : .original)
                .scaledToFit()
                .foregroundStyle(selected == tab ? Color.white : tab.tint)
                .frame(width: 26, height: 26)
              Text(tab.rawValue).font(.system(size: 12, weight: .semibold))
                .foregroundStyle(selected == tab ? .white : Brand.muted)
            }
          }
          .frame(maxWidth: .infinity)
          .frame(height: 62)
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
      }
    }
    .padding(5)
    .background {
      RoundedRectangle(cornerRadius: 27, style: .continuous)
        .fill(.ultraThinMaterial)
        .overlay {
          RoundedRectangle(cornerRadius: 27, style: .continuous)
            .stroke(.white.opacity(0.76), lineWidth: 1)
        }
        .shadow(color: Brand.deepPurple.opacity(0.07), radius: 12, y: 4)
    }
    .padding(.horizontal, 8)
    .padding(.top, 4)
    .padding(.bottom, 5)
    .background {
      Rectangle().fill(.ultraThinMaterial).ignoresSafeArea(edges: .bottom)
    }
    .transaction { $0.disablesAnimations = false }
  }
}
