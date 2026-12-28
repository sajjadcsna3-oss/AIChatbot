import Foundation

/// Product IDs
enum SubscriptionConfiguration {
  static let monthlyProductID = "com.example.aichatbot.premium.monthly"
  static let yearlyProductID = "com.example.aichatbot.premium.yearly"
  static let lifetimeProductID = "com.example.aichatbot.premium.lifetime"

  static let autoRenewableProductIDs = [monthlyProductID, yearlyProductID]
  static let lifetimeProductIDs = [lifetimeProductID]
  static let allProductIDs = autoRenewableProductIDs + lifetimeProductIDs
}
