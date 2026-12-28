import Foundation

enum FirebaseError: LocalizedError {
  case notConfigured
  case badResponse
  case api(String)

  var errorDescription: String? {
    switch self {
    case .notConfigured:
      return
        "Firebase configuration is missing. Check the database URL and GoogleService-Info.plist."
    case .badResponse:
      return "Firebase returned an unreadable answer."
    case .api(let m):
      return m
    }
  }
}

enum ChatError: LocalizedError {
  case missingKey(String)
  case api(String)
  case serviceUnavailable
  case badResponse

  var errorDescription: String? {
    switch self {
    case .missingKey(let m): return m
    case .api(let m): return m
    case .serviceUnavailable:
      return
        "The AI scanner is temporarily unavailable because its secure service has not been deployed. Your selected photos are still here. Try again after the service is ready."
    case .badResponse: return "Could not read the server response."
    }
  }
}
