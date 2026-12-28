import SwiftUI

struct SettingsView: View {
  @EnvironmentObject private var store: AppStore
  @EnvironmentObject private var subscription: SubscriptionStore
  let navigate: (Route) -> Void
  @AppStorage("lumina.voiceEnabled") private var voiceEnabled = true
  @AppStorage("lumina.saveHistory") private var saveHistory = true
  @AppStorage("lumina.notifications") private var notifications = false
  @AppStorage("lumina.morningReminder") private var morningReminder = false
  @AppStorage("lumina.enabledTools") private var enabledTools = "__all__"
  @AppStorage("lumina.language") private var language = "English"
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Settings")
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          Text("Customize your AI chatbot experience").foregroundStyle(Brand.muted)
          Button {
            navigate(.pro)
          } label: {
            HStack {
              AssetIcon(name: "ProIcon", size: 30)
              VStack(alignment: .leading) {
                Text(subscription.hasPro ? "Pro is active" : "Upgrade to Pro").font(.headline)
                Text(
                  subscription.hasPro
                    ? "Manage your premium plan" : "See plans and Apple storefront prices"
                ).font(.caption)
              }
              Spacer()
              Image(systemName: "arrow.right")
            }.foregroundStyle(.white).padding(20).background(
              Brand.gradient, in: RoundedRectangle(cornerRadius: 22))
          }
          SectionTitle(title: "ACCOUNT & API")
          Card {
            VStack(spacing: 15) {
              settingRow("Profile", "Anonymous account", "IconProfile")
              Divider()
              settingRow("Firebase", store.firebaseStatus, "AiIcon")
              Divider()
              settingRow("AI model", "Gemini via Firebase AI Logic", "ToolsIcon")
            }
          }
          Button {
            navigate(.usage)
          } label: {
            HStack(spacing: 14) {
              AssetIcon(name: "ToolsIcon", size: 28)
              VStack(alignment: .leading, spacing: 4) {
                Text("Usage & Activity").font(.headline).foregroundStyle(Brand.text)
                Text("Chats, AI tokens, tool runs, and AI status")
                  .font(.caption).foregroundStyle(Brand.muted)
              }
              Spacer()
              Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(
                Brand.muted)
            }
            .padding(17).background(.white, in: RoundedRectangle(cornerRadius: 18))
          }
          .buttonStyle(.plain)
          SectionTitle(title: "PREFERENCES")
          Card {
            VStack(spacing: 15) {
              Picker("Language", selection: $language) {
                Text("English").tag("English")
                Text("Urdu").tag("Urdu")
              }
              Divider()
              Toggle("Voice Input", isOn: $voiceEnabled)
            }
          }
          SectionTitle(title: "TOOLS")
          Card {
            VStack(spacing: 15) {
              ForEach(ToolKind.allCases) { kind in
                Toggle(
                  kind.rawValue,
                  isOn: Binding(
                    get: { toolEnabled(kind) },
                    set: { setTool(kind, enabled: $0) }
                  ))
                if kind != ToolKind.allCases.last { Divider() }
              }
            }
          }
          SectionTitle(title: "SYNC & PRIVACY")
          Card {
            VStack(spacing: 15) {
              Toggle("Save Chat History", isOn: $saveHistory)
              Divider()
              Toggle("Notifications", isOn: $notifications)
              Divider()
              Toggle("Morning Reminder", isOn: $morningReminder)
              Divider()
              settingRow("Cloud Sync", store.firebaseStatus, "HistoryIcon")
            }
          }
          SectionTitle(title: "LEGAL")
          Card {
            VStack(spacing: 14) {
              Link(destination: LegalLinks.privacyPolicy) {
                Label("Privacy Policy", systemImage: "hand.raised")
                  .frame(maxWidth: .infinity, alignment: .leading)
              }
              Divider()
              Link(destination: LegalLinks.termsOfUse) {
                Label("Terms of Use", systemImage: "doc.text")
                  .frame(maxWidth: .infinity, alignment: .leading)
              }
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Brand.purple)
          }
          SectionTitle(title: "APP INFO")
          Card {
            VStack(spacing: 12) {
              settingRow("Version", "1.0", "SettingsIcon")
              Text(
                "AI uses Firebase AI Logic with the Gemini Developer API. Chat history syncs through Realtime Database. No paid API key is included in the app."
              )
              .font(.caption).foregroundStyle(Brand.muted)
            }
          }
          Button("Saved History") { navigate(.history) }.frame(maxWidth: .infinity).padding()
        }.padding(20)
      }
    }.background(Brand.background)
      .onChange(of: notifications) { _, _ in updateReminder() }
      .onChange(of: morningReminder) { _, _ in updateReminder() }
      .onChange(of: saveHistory) { _, value in store.updateHistoryPreference(enabled: value) }
  }
  private func updateReminder() {
    Task { await ReminderService.update(enabled: notifications && morningReminder) }
  }
  private func toolEnabled(_ kind: ToolKind) -> Bool {
    enabledTools == "__all__"
      || Set(enabledTools.components(separatedBy: "|")).contains(kind.rawValue)
  }
  private func setTool(_ kind: ToolKind, enabled: Bool) {
    var selected =
      enabledTools == "__all__"
      ? Set(ToolKind.allCases.map(\.rawValue))
      : Set(enabledTools.components(separatedBy: "|"))
    if enabled { selected.insert(kind.rawValue) } else { selected.remove(kind.rawValue) }
    enabledTools = selected.isEmpty ? "__none__" : selected.sorted().joined(separator: "|")
  }
  private func settingRow(_ name: String, _ value: String, _ icon: String) -> some View {
    HStack(spacing: 12) {
      if icon == "IconProfile" {
        Image(systemName: "person.crop.circle.fill")
          .font(.system(size: 21))
          .foregroundStyle(Brand.purple)
          .frame(width: 22, height: 22)
      } else {
        AssetIcon(name: icon, size: 22)
      }
      Text(name).foregroundStyle(Brand.text)
      Spacer()
      Text(value).font(.caption).foregroundStyle(Brand.muted).lineLimit(1)
    }.font(.subheadline)
  }
}
