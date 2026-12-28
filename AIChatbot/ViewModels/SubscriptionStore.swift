import Combine
import Foundation
import StoreKit
import SwiftUI

@MainActor
final class SubscriptionStore: ObservableObject {
  @Published var products: [Product] = []
  @Published var errorMessage: String?
  @Published var resultMessage: String?
  @Published var hasPro = false
  @Published private(set) var isLoading = false
  @Published private(set) var isPurchasing = false
  @Published private(set) var isRestoring = false
  static let identifiers = SubscriptionConfiguration.allProductIDs
  private var transactionUpdates: Task<Void, Never>?
  private var entitlementMonitor: Task<Void, Never>?
  private weak var appStore: AppStore?
  @Published private(set) var currentProductID: String?
  @Published private(set) var expirationDate: Date?
  @Published private(set) var willAutoRenew: Bool?

  init(appStore: AppStore) {
    self.appStore = appStore
  }

  func startObservingTransactions() {
    if transactionUpdates == nil {
      transactionUpdates = Task { [weak self] in
        for await result in Transaction.updates {
          guard let self else { return }
          if case .verified(let transaction) = result {
            await transaction.finish()
            let alreadyHadPremium = self.hasPro
            await self.refresh()
            if !alreadyHadPremium && self.hasPro {
              self.resultMessage = "Your Premium access is active."
            }
          }
        }
      }
    }
    if entitlementMonitor == nil {
      entitlementMonitor = Task { [weak self] in
        while !Task.isCancelled {
          do { try await Task.sleep(for: .seconds(60)) } catch { return }
          guard let self else { return }
          await self.refresh()
        }
      }
    }
  }

  func load() async {
    guard !isLoading else { return }
    isLoading = true
    errorMessage = nil
    resultMessage = nil
    defer { isLoading = false }
    do {
      let fetchedProducts = try await Product.products(for: Self.identifiers)
      let productsByID = Dictionary(uniqueKeysWithValues: fetchedProducts.map { ($0.id, $0) })
      products = SubscriptionConfiguration.allProductIDs.compactMap { productsByID[$0] }
      await refresh()
      if products.isEmpty {
        errorMessage =
          "No App Store products are available yet. Replace the temporary IDs in SubscriptionConfiguration before release."
      }
    } catch {
      products = []
      errorMessage = error.localizedDescription
    }
  }

  func purchase(_ product: Product) async {
    guard !isPurchasing else { return }
    isPurchasing = true
    errorMessage = nil
    resultMessage = nil
    defer { isPurchasing = false }
    do {
      let result = try await product.purchase()
      switch result {
      case .success(.verified(let transaction)):
        await transaction.finish()
        await refresh()
        resultMessage =
          hasPro
          ? "Purchase successful. Premium features are unlocked."
          : "Purchase completed. StoreKit is updating your Premium access."
      case .success(.unverified(_, _)):
        errorMessage = "Apple could not verify this purchase. Please try again or contact support."
      case .pending:
        resultMessage =
          "Your purchase is pending approval. Premium will unlock when Apple confirms it."
      case .userCancelled:
        resultMessage = "Purchase canceled. You were not charged."
      @unknown default:
        errorMessage = "The purchase could not be completed. Please try again."
      }
    } catch { errorMessage = error.localizedDescription }
  }

  func refresh() async {
    hasPro = false
    var activeProductID: String?
    var activeExpirationDate: Date?
    for await result in Transaction.currentEntitlements {
      guard case .verified(let transaction) = result,
        Self.identifiers.contains(transaction.productID),
        transaction.revocationDate == nil
      else { continue }
      if let expirationDate = transaction.expirationDate, expirationDate <= Date() { continue }
      hasPro = true
      activeProductID = transaction.productID
      activeExpirationDate = transaction.expirationDate
      if SubscriptionConfiguration.lifetimeProductIDs.contains(transaction.productID) { break }
    }
    var renews = willAutoRenew
    if let activeProductID,
      SubscriptionConfiguration.autoRenewableProductIDs.contains(activeProductID),
      let product = products.first(where: { $0.id == activeProductID }),
      let subscription = product.subscription,
      let statuses = try? await subscription.status
    {
      for status in statuses where status.state == .subscribed || status.state == .inGracePeriod {
        if case .verified(let info) = status.renewalInfo {
          renews = info.willAutoRenew
          break
        }
      }
    } else if !hasPro || currentProductID != activeProductID
      || SubscriptionConfiguration.lifetimeProductIDs.contains(activeProductID ?? "")
    {
      renews = nil
    }
    appStore?.subscribed = hasPro
    currentProductID = activeProductID
    expirationDate = activeExpirationDate
    willAutoRenew = renews
  }

  func restore() async {
    guard !isRestoring else { return }
    isRestoring = true
    errorMessage = nil
    resultMessage = nil
    defer { isRestoring = false }
    do {
      try await StoreKit.AppStore.sync()
      await refresh()
      resultMessage =
        hasPro
        ? "Purchases restored. Premium is active."
        : "No active Premium purchase was found for this Apple Account."
    } catch { errorMessage = error.localizedDescription }
  }

  deinit {
    transactionUpdates?.cancel()
    entitlementMonitor?.cancel()
  }
}
