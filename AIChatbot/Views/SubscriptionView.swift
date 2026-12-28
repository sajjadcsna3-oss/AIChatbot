import SwiftUI

private enum SubscriptionPlan: String, CaseIterable, Identifiable {
  case free = "Free"
  case pro = "Pro"

  var id: String { rawValue }

  var icon: String {
    switch self {
    case .free: return "person.fill"
    case .pro: return "crown.fill"
    }
  }

  var summary: String {
    switch self {
    case .free: return "Everything you need to get started."
    case .pro: return "More power for everyday AI work."
    }
  }

  var features: [String] {
    switch self {
    case .free:
      return ["ChatGPT chat", "Coin and PDF scanners", "Saved history on this Mac"]
    case .pro:
      return ["Higher usage limits", "Priority AI responses", "Advanced tools as they launch"]
    }
  }
}

struct SubscriptionView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var settingsVM: SettingsViewModel
  @State private var selectedPlan: SubscriptionPlan = .pro
  @State private var showMessage = false
  @State private var message = ""

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        HStack {
          BackButton("Settings") {
            settingsVM.showSubscription = false
            state.menu = .settings
          }
          Spacer()
          Text("Current plan: Free")
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.appMuted)
        }

        TabHeader(
          icon: "crown.fill", title: "Subscription",
          subtitle: "Choose the plan that fits your AI workflow.")

        VStack(alignment: .leading, spacing: 8) {
          Text("Unlock more from your assistant")
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.white)
          Text(
            "Your free plan is active. Pro features will become available as soon as billing is connected."
          )
          .font(.system(size: 14))
          .foregroundColor(.white.opacity(0.84))
          .fixedSize(horizontal: false, vertical: true)
        }
        .padding(26)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.appPurple.opacity(0.24), radius: 16, y: 8)

        HStack(alignment: .top, spacing: 18) {
          ForEach(SubscriptionPlan.allCases) { plan in
            planCard(plan)
          }
        }

        VStack(alignment: .leading, spacing: 16) {
          Text("Your usage")
            .font(.system(size: 18, weight: .bold))
            .foregroundColor(.appInk)
          HStack(spacing: 12) {
            UsagePill(title: "API requests", value: "\(state.apiCalls)")
            UsagePill(title: "Tokens used", value: state.tokensText)
            UsagePill(title: "Tools run", value: "\(state.toolsRun)")
          }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()

        HStack(spacing: 12) {
          Button("Restore purchases") {
            message = "Purchases are not configured for this build yet."
            showMessage = true
          }
          .buttonStyle(.bordered)

          Button(selectedPlan == .pro ? "Continue with Pro" : "Keep Free") {
            if selectedPlan == .free {
              message = "You are already using the Free plan."
            } else {
              message = "Pro billing will be available after App Store products are configured."
            }
            showMessage = true
          }
          .buttonStyle(.borderedProminent)
          .tint(.appPurple)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)

        Text(
          "Subscriptions and payments are not active yet. No charge can be made from this screen."
        )
        .font(.system(size: 12))
        .foregroundColor(.appMuted)
        .frame(maxWidth: .infinity, alignment: .center)
      }
      .padding(.horizontal, 40)
      .padding(.top, 30)
      .padding(.bottom, 32)
    }
    .alert("Subscription", isPresented: $showMessage) {
      Button("OK", role: .cancel) {}
    } message: {
      Text(message)
    }
  }

  private func planCard(_ plan: SubscriptionPlan) -> some View {
    Button {
      selectedPlan = plan
    } label: {
      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Image(systemName: plan.icon)
            .foregroundColor(plan == .pro ? .appPurple : .appMuted)
            .frame(width: 40, height: 40)
            .background(plan == .pro ? Color.appPurpleSoft : Color.gray.opacity(0.12))
            .clipShape(Circle())
          Spacer()
          if plan == .free {
            Text("ACTIVE")
              .font(.system(size: 10, weight: .bold))
              .foregroundColor(.appGreen)
          } else {
            Text("COMING SOON")
              .font(.system(size: 10, weight: .bold))
              .foregroundColor(.appPurple)
          }
        }
        Text(plan.rawValue)
          .font(.system(size: 22, weight: .bold))
          .foregroundColor(.appInk)
        Text(plan.summary)
          .font(.system(size: 13))
          .foregroundColor(.appMuted)
          .fixedSize(horizontal: false, vertical: true)
        VStack(alignment: .leading, spacing: 10) {
          ForEach(plan.features, id: \.self) { feature in
            Label(feature, systemImage: "checkmark.circle.fill")
              .font(.system(size: 13, weight: .medium))
              .foregroundColor(.appInk)
          }
        }
        Spacer(minLength: 8)
        Text(selectedPlan == plan ? "Selected" : "Choose plan")
          .font(.system(size: 13, weight: .semibold))
          .foregroundColor(selectedPlan == plan ? .white : .appPurple)
          .frame(maxWidth: .infinity)
          .frame(height: 40)
          .background(
            selectedPlan == plan
              ? AppTheme.mainGradient
              : LinearGradient(
                colors: [Color.appPurpleSoft, Color.appPurpleSoft], startPoint: .leading,
                endPoint: .trailing)
          )
          .clipShape(Capsule())
      }
      .padding(22)
      .frame(maxWidth: .infinity, minHeight: 280, alignment: .topLeading)
      .background(Color.appSurface.opacity(0.94))
      .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
          .stroke(selectedPlan == plan ? Color.appPurple : Color.clear, lineWidth: 2)
      }
      .shadow(color: Color.appPurple.opacity(selectedPlan == plan ? 0.16 : 0.06), radius: 12, y: 5)
    }
    .buttonStyle(.plain)
  }
}

private struct UsagePill: View {
  let title: String
  let value: String

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(value)
        .font(.system(size: 20, weight: .bold))
        .foregroundColor(.appPurple)
      Text(title)
        .font(.system(size: 12))
        .foregroundColor(.appMuted)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(14)
    .background(Color.appPurpleSoft)
    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
  }
}
