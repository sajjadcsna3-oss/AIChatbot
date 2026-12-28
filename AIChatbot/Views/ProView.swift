import StoreKit
import SwiftUI

struct ProView: View {
  @EnvironmentObject private var subscription: SubscriptionStore
  @Environment(\.dismiss) private var dismiss
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @State private var selectedProductID: String?
  @State private var showManageSubscriptions = false
  private var productColumns: [GridItem] {
    horizontalSizeClass == .regular
      ? [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
      : [GridItem(.flexible())]
  }
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Pro Subscription", back: { dismiss() })
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          VStack(alignment: .leading, spacing: 12) {
            Label(
              subscription.hasPro ? "PRO IS ACTIVE" : "PREMIUM SUBSCRIPTION",
              systemImage: "crown.fill"
            )
            .font(.caption.bold()).tracking(1)
            Text(
              subscription.hasPro ? "Your assistant,\nwith Pro." : "More from your\nAI assistant."
            )
            .font(.system(size: horizontalSizeClass == .regular ? 40 : 31, weight: .bold))
            Text("Choose monthly, yearly, or one-time Lifetime Premium access.")
              .font(.subheadline)
          }.foregroundStyle(.white)
            .frame(
              maxWidth: .infinity, minHeight: horizontalSizeClass == .regular ? 220 : 185,
              alignment: .leading
            )
            .padding(horizontalSizeClass == .regular ? 32 : 23)
            .background(Brand.gradient, in: RoundedRectangle(cornerRadius: 27))
            .frame(maxWidth: 880)
          SectionTitle(title: "WHAT YOU GET")
          Card {
            VStack(alignment: .leading, spacing: 14) {
              ForEach(
                [
                  "AI chat and saved conversations", "Coin identification and details",
                  "PDF summaries and document Q&A", "Voice input and assistant responses",
                  "Export chats and results to PDF",
                ], id: \.self
              ) { benefit in
                Label(benefit, systemImage: "checkmark.circle.fill").font(.subheadline)
                  .foregroundStyle(Brand.text)
              }
            }
          }
          SectionTitle(title: subscription.hasPro ? "YOUR PLAN" : "CHOOSE A PLAN")
          if subscription.isLoading && subscription.products.isEmpty {
            Card {
              HStack(spacing: 12) {
                ProgressView()
                Text("Loading subscription prices from the App Store…")
                  .font(.subheadline).foregroundStyle(Brand.muted)
              }.frame(maxWidth: .infinity, alignment: .leading)
            }
          } else if subscription.products.isEmpty {
            Card {
              VStack(alignment: .leading, spacing: 12) {
                Label("Plans are not available", systemImage: "storefront")
                  .font(.headline).foregroundStyle(Brand.text)
                Text(
                  "Replace the temporary IDs in SubscriptionConfiguration.swift with your App Store Connect product IDs. Prices will appear here when the products are available to StoreKit."
                )
                .font(.subheadline).foregroundStyle(Brand.muted)
                Button {
                  Task { await subscription.load() }
                } label: {
                  Label("Try again", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
                .tint(Brand.purple)
                if let error = subscription.errorMessage {
                  Text(error).font(.caption).foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                }
              }.frame(maxWidth: .infinity, alignment: .leading)
            }
          } else {
            LazyVGrid(columns: productColumns, spacing: 14) {
              ForEach(subscription.products, id: \.id) { product in
                Button {
                  selectedProductID = product.id
                } label: {
                  HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                      Text(product.displayName).font(.headline).foregroundStyle(Brand.text)
                      Text(product.description).font(.caption).foregroundStyle(Brand.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 4)
                    VStack(alignment: .trailing, spacing: 6) {
                      Text(priceLabel(for: product)).font(.headline).foregroundStyle(Brand.purple)
                      Image(
                        systemName: selectedProductID == product.id
                          ? "checkmark.circle.fill" : "circle"
                      )
                      .foregroundStyle(Brand.purple)
                    }
                  }
                  .padding(18)
                  .frame(maxWidth: .infinity, minHeight: 90, alignment: .leading)
                  .background(.white, in: RoundedRectangle(cornerRadius: 18))
                  .overlay(
                    RoundedRectangle(cornerRadius: 18).stroke(
                      selectedProductID == product.id ? Brand.purple : Brand.purple.opacity(0.08),
                      lineWidth: selectedProductID == product.id ? 2 : 1))
                }.buttonStyle(.plain)
              }
            }
          }
          if let error = subscription.errorMessage, !subscription.products.isEmpty {
            Label(error, systemImage: "exclamationmark.triangle.fill")
              .font(.caption).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
          }
          if subscription.hasPro {
            Card {
              VStack(alignment: .leading, spacing: 8) {
                Label("Premium is active", systemImage: "checkmark.seal.fill")
                  .font(.headline).foregroundStyle(.green)
                if let product = subscription.products.first(where: {
                  $0.id == subscription.currentProductID
                }) {
                  Text(product.displayName).font(.subheadline.weight(.semibold)).foregroundStyle(
                    Brand.text)
                }
                if let expirationDate = subscription.expirationDate {
                  Text(
                    subscription.willAutoRenew == false
                      ? "Access until \(expirationDate.formatted(date: .long, time: .omitted)). Renewal is turned off."
                      : "Next renewal: \(expirationDate.formatted(date: .long, time: .omitted))"
                  )
                  .font(.caption).foregroundStyle(Brand.muted)
                } else if let activeProductID = subscription.currentProductID,
                  SubscriptionConfiguration.lifetimeProductIDs.contains(activeProductID)
                {
                  Text("Lifetime access. This purchase does not renew.")
                    .font(.caption).foregroundStyle(Brand.muted)
                }
              }.frame(maxWidth: .infinity, alignment: .leading)
            }
            if let activeProductID = subscription.currentProductID,
              SubscriptionConfiguration.autoRenewableProductIDs.contains(activeProductID)
            {
              Button {
                showManageSubscriptions = true
              } label: {
                Label("Manage Subscription", systemImage: "gearshape")
                  .frame(maxWidth: .infinity)
              }
              .buttonStyle(.bordered)
              .tint(Brand.purple)
            }
          } else {
            let selectedProduct = subscription.products.first { $0.id == selectedProductID }
            PrimaryButton(
              title: subscription.isPurchasing
                ? "Contacting the App Store…"
                : selectedProduct.map { "Subscribe · \(priceLabel(for: $0))" } ?? "Choose a plan",
              icon: "AiIcon"
            ) {
              if let selectedProduct { Task { await subscription.purchase(selectedProduct) } }
            }
            .disabled(
              selectedProduct == nil || subscription.isLoading || subscription.isPurchasing
                || subscription.isRestoring)
          }
          Button(subscription.isRestoring ? "Restoring purchases…" : "Restore Purchases") {
            Task { await subscription.restore() }
          }
          .frame(maxWidth: .infinity).font(.subheadline)
          .disabled(subscription.isRestoring || subscription.isPurchasing)
          Text(
            "Prices and billing periods are supplied by Apple for the selected plan. Monthly and yearly plans renew unless canceled in your Apple Account settings. Lifetime is a one-time purchase."
          )
          .font(.caption).foregroundStyle(Brand.muted).multilineTextAlignment(.center)
          .frame(maxWidth: .infinity)
          HStack(spacing: 18) {
            Link("Privacy Policy", destination: LegalLinks.privacyPolicy)
            Link("Terms of Use", destination: LegalLinks.termsOfUse)
          }
          .font(.caption.weight(.medium))
          .foregroundStyle(Brand.purple)
          .frame(maxWidth: .infinity)
        }
        .padding(20)
        .frame(maxWidth: 880)
        .frame(maxWidth: .infinity, alignment: .top)
      }
    }
    .background(Brand.background)
    .manageSubscriptionsSheet(isPresented: $showManageSubscriptions)
    .task {
      if subscription.products.isEmpty { await subscription.load() }
    }
    .onChange(of: subscription.products.map(\.id)) { _, ids in
      if !ids.contains(selectedProductID ?? "") { selectedProductID = ids.first }
    }
    .alert(
      "Subscription",
      isPresented: Binding(
        get: { subscription.resultMessage != nil },
        set: { if !$0 { subscription.resultMessage = nil } }
      )
    ) {
      Button("OK", role: .cancel) { subscription.resultMessage = nil }
    } message: {
      Text(subscription.resultMessage ?? "")
    }
  }

  private func priceLabel(for product: Product) -> String {
    guard let period = product.subscription?.subscriptionPeriod else { return product.displayPrice }
    let unit: String
    switch period.unit {
    case .day: unit = "day"
    case .week: unit = "week"
    case .month: unit = "month"
    case .year: unit = "year"
    @unknown default: return product.displayPrice
    }
    let interval = period.value == 1 ? unit : "\(period.value) \(unit)s"
    return "\(product.displayPrice) / \(interval)"
  }
}
