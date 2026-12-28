import SwiftUI

struct OnboardingFlow: View {
  @Binding var onboarded: Bool
  @EnvironmentObject private var store: AppStore
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @AppStorage("lumina.enabledTools") private var enabledTools = "__all__"
  @AppStorage("lumina.startTab") private var savedStartTab = AppTab.chat.rawValue
  @AppStorage("lumina.notifications") private var savedNotifications = false
  @AppStorage("lumina.morningReminder") private var savedReminder = false
  @State private var step = 1
  @State private var selected = "Chat with AI"
  @State private var enabled: Set<String> = Set(ToolKind.allCases.map(\.rawValue))
  @State private var notifications = false
  @State private var reminder = false
  var body: some View {
    VStack(spacing: 0) {
      HStack {
        if step > 1 {
          Button {
            step -= 1
          } label: {
            Image(systemName: "chevron.left").font(.title3)
          }
        }
        Spacer()
        Text("STEP \(step) OF 4").font(.system(size: 12, weight: .bold)).tracking(1)
          .foregroundStyle(Brand.purple)
        Spacer()
        Button("Skip") { finish() }.font(.subheadline)
      }.padding(.horizontal, 23).padding(.top, 18)
      HStack(spacing: 6) {
        ForEach(1...4, id: \.self) { n in
          Capsule().fill(n <= step ? Brand.purple : Brand.lavender).frame(height: 4)
        }
      }.padding(.horizontal, 23).padding(.top, 20)
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          if step == 1 {
            welcome
          } else if step == 2 {
            needs
          } else if step == 3 {
            tools
          } else {
            sync
          }
        }.padding(23).frame(maxWidth: .infinity, alignment: .leading)
      }
      PrimaryButton(title: step == 4 ? "Start chatting" : step == 1 ? "Get started" : "Continue") {
        if step == 4 { finish() } else { step += 1 }
      }.padding(.horizontal, 23).padding(.bottom, 16)
      if step == 4 {
        Text("Your chats sync when Firebase is connected.").font(.caption).foregroundStyle(
          Brand.muted
        ).padding(.bottom, 12)
      }
    }
    .background(Brand.background.ignoresSafeArea())
    .modifier(DeviceAdaptiveContentWidth())
    .frame(maxWidth: horizontalSizeClass == .regular ? 720 : .infinity)
    .frame(maxWidth: .infinity)
  }
  private func finish() {
    enabledTools = enabled.sorted().joined(separator: "|")
    if enabledTools.isEmpty { enabledTools = "__none__" }
    savedNotifications = notifications
    savedReminder = reminder
    switch selected {
    case "Scan a coin": savedStartTab = AppTab.coin.rawValue
    case "Scan a PDF": savedStartTab = AppTab.pdf.rawValue
    case "Summarize text": savedStartTab = AppTab.tools.rawValue
    default: savedStartTab = AppTab.chat.rawValue
    }
    Task { await ReminderService.update(enabled: notifications && reminder) }
    onboarded = true
  }
  private var welcome: some View {
    VStack(alignment: .leading, spacing: 17) {
      Image("MascotHero").resizable().scaledToFit().frame(maxWidth: .infinity).frame(height: 260)
      Text("YOUR AI ASSISTANT").font(.caption.bold()).tracking(1.5).foregroundStyle(Brand.purple)
      Text("Ask anything.\nScan anything.").font(.system(size: 35, weight: .bold)).foregroundStyle(
        Brand.text)
      Text("Chat with AI, scan a coin, or read a PDF — all in one place.").font(.system(size: 16))
        .foregroundStyle(Brand.muted)
      HStack {
        Label("AI Chat", systemImage: "sparkles")
        Label("Coin Valuer", systemImage: "circle.hexagongrid")
        Label("PDF Reader", systemImage: "doc.text")
      }
      .font(.system(size: 11, weight: .semibold)).foregroundStyle(Brand.purple).padding(12)
      .background(.white, in: Capsule())
    }
  }
  private var needs: some View {
    VStack(alignment: .leading, spacing: 15) {
      AssetIcon(name: "ChatIcon", size: 40)
      Text("What do you need?").font(.system(size: 32, weight: .bold)).foregroundStyle(Brand.text)
      Text("Pick one to start. You can change this anytime.").foregroundStyle(Brand.muted)
      ForEach(["Chat with AI", "Scan a coin", "Scan a PDF", "Summarize text"], id: \.self) {
        choice in
        Button {
          selected = choice
        } label: {
          HStack(spacing: 14) {
            AssetIcon(
              name: choice == "Scan a coin"
                ? "CoinIcon"
                : choice == "Scan a PDF"
                  ? "PDFScannerIcon" : choice == "Summarize text" ? "AiIcon" : "ChatIcon", size: 25)
            VStack(alignment: .leading, spacing: 4) {
              Text(choice).font(.system(size: 17, weight: .semibold)).foregroundStyle(Brand.text)
              Text(
                choice == "Scan a coin"
                  ? "Identify and learn about coins."
                  : choice == "Scan a PDF"
                    ? "Get summary and insights."
                    : choice == "Summarize text"
                      ? "Turn long text into key points." : "Ask anything, get instant answers."
              ).font(.system(size: 13)).foregroundStyle(Brand.muted)
            }
            Spacer()
            Image(systemName: selected == choice ? "largecircle.fill.circle" : "circle")
              .foregroundStyle(Brand.purple)
          }.padding(17).background(.white, in: RoundedRectangle(cornerRadius: 18))
            .overlay(
              RoundedRectangle(cornerRadius: 18).stroke(
                selected == choice ? Brand.purple : .clear, lineWidth: 2))
        }.buttonStyle(.plain)
      }
    }
  }
  private var tools: some View {
    VStack(alignment: .leading, spacing: 15) {
      AssetIcon(name: "ToolsIcon", size: 40)
      Text("Choose your tools").font(.system(size: 32, weight: .bold)).foregroundStyle(Brand.text)
      Text("These tools will appear in your mobile navigation and Tools hub.").foregroundStyle(
        Brand.muted)
      ForEach(ToolKind.allCases) { kind in
        HStack(spacing: 15) {
          AssetIcon(name: kind.icon, size: 25)
          VStack(alignment: .leading, spacing: 4) {
            Text(kind.rawValue).font(.system(size: 16, weight: .semibold)).foregroundStyle(
              Brand.text)
            Text(kind.subtitle).font(.system(size: 12)).foregroundStyle(Brand.muted)
          }
          Spacer()
          Toggle(
            kind.rawValue,
            isOn: Binding(
              get: { enabled.contains(kind.rawValue) },
              set: {
                if $0 { enabled.insert(kind.rawValue) } else { enabled.remove(kind.rawValue) }
              })
          ).labelsHidden()
        }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 18))
      }
      Text("You can customize these anytime in Settings.").font(.footnote).foregroundStyle(
        Brand.muted)
    }
  }
  private var sync: some View {
    VStack(alignment: .leading, spacing: 17) {
      Image(systemName: "arrow.triangle.2.circlepath.icloud.fill").font(.system(size: 55))
        .foregroundStyle(Brand.purple).frame(maxWidth: .infinity).padding(.top, 30)
      Text("Sync it. Start it.").font(.system(size: 32, weight: .bold)).foregroundStyle(Brand.text)
      Text("Connect once, then start chatting across all your devices.").foregroundStyle(
        Brand.muted)
      Card {
        VStack(alignment: .leading, spacing: 18) {
          Label("Ready on iPhone", systemImage: "iphone").font(.headline).foregroundStyle(
            Brand.purple)
          Divider()
          HStack {
            AssetIcon(name: "AiIcon")
            Text("Firebase sync")
            Spacer()
            Text(store.firebaseStatus).foregroundStyle(Brand.muted)
          }
          Toggle("Notifications", isOn: $notifications)
          Toggle("Morning reminder", isOn: $reminder)
        }
      }
      Card {
        Label("Your chats are saved locally and synced when connected.", systemImage: "lock.shield")
          .font(.subheadline).foregroundStyle(Brand.muted)
      }
    }
  }
}
