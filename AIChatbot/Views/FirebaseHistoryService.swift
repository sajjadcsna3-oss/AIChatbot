import Foundation
import Security

actor FirebaseHistoryService {
  static let shared = FirebaseHistoryService()

  private struct Session {
    let userID: String
    let token: String
    let expires: Date
  }

  private var session: Session?
  private var authenticationTask: Task<Session, Error>?
  private let keychainAccount = "firebase-refresh-token"

  private var webAPIKey: String? {
    guard let url = Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist"),
      let data = try? Data(contentsOf: url),
      let values = try? PropertyListSerialization.propertyList(from: data, format: nil)
        as? [String: Any]
    else { return nil }
    return values["API_KEY"] as? String
  }

  private func authenticate() async throws -> Session {
    if let session, session.expires > Date().addingTimeInterval(60) { return session }
    if let authenticationTask { return try await authenticationTask.value }

    let task = Task { try await obtainSession() }
    authenticationTask = task
    do {
      let result = try await task.value
      authenticationTask = nil
      return result
    } catch {
      authenticationTask = nil
      throw error
    }
  }

  private func obtainSession(forceFresh: Bool = false) async throws -> Session {
    guard let key = webAPIKey else { throw FirebaseError.notConfigured }

    if !forceFresh, let refreshToken = readRefreshToken() {
      var request = URLRequest(
        url: URL(string: "https://securetoken.googleapis.com/v1/token?key=\(key)")!)
      request.httpMethod = "POST"
      request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
      var form = URLComponents()
      form.queryItems = [
        URLQueryItem(name: "grant_type", value: "refresh_token"),
        URLQueryItem(name: "refresh_token", value: refreshToken),
      ]
      request.httpBody = form.percentEncodedQuery?.data(using: .utf8)
      if let values = try? await json(request),
        let token = values["id_token"] as? String,
        let userID = values["user_id"] as? String
      {
        if let refreshed = values["refresh_token"] as? String { saveRefreshToken(refreshed) }
        let seconds = TimeInterval(values["expires_in"] as? String ?? "3600") ?? 3600
        let result = Session(
          userID: userID, token: token, expires: Date().addingTimeInterval(seconds))
        session = result
        return result
      }
    }

    var request = URLRequest(
      url: URL(string: "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=\(key)")!)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = Data("{\"returnSecureToken\":true}".utf8)
    let values = try await json(request)
    guard let token = values["idToken"] as? String,
      let userID = values["localId"] as? String,
      let refreshToken = values["refreshToken"] as? String
    else { throw FirebaseError.badResponse }
    saveRefreshToken(refreshToken)
    let seconds = TimeInterval(values["expiresIn"] as? String ?? "3600") ?? 3600
    let result = Session(userID: userID, token: token, expires: Date().addingTimeInterval(seconds))
    session = result
    return result
  }

  /// Firebase session
  func idToken() async throws -> String {
    try await authenticate().token
  }

  /// Key handling
  func openAIKey() async throws -> String {
    // Fresh token
    let user = try await obtainSession(forceFresh: true)
    return try await readOpenAIKey(for: user)
  }

  private func readOpenAIKey(for user: Session) async throws -> String {
    guard let base = URL(string: AppConfiguration.firebaseDatabaseURL) else {
      throw FirebaseError.notConfigured
    }
    let paths = ["AIChat bot.json"]
    // Legacy formats
    func findKey(_ value: Any) -> String? {
      if let string = value as? String,
        string.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("sk-")
      {
        return string.trimmingCharacters(in: .whitespacesAndNewlines)
      }
      if let dictionary = value as? [String: Any] {
        for child in dictionary.values {
          if let found = findKey(child) { return found }
        }
      }
      if let array = value as? [Any] {
        for child in array {
          if let found = findKey(child) { return found }
        }
      }
      return nil
    }
    var key: String?
    var lastStatus = 0
    var payloadBytes = 0
    for path in paths {
      // URL compatibility
      let encodedToken =
        user.token.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? user.token
      guard let url = URL(string: "\(base.absoluteString)/AIChat%20bot.json?auth=\(encodedToken)")
      else { continue }
      var request = URLRequest(url: url)
      // Token header
      request.setValue("Bearer \(user.token)", forHTTPHeaderField: "Authorization")
      let (data, response) = try await URLSession.shared.data(for: request)
      payloadBytes = data.count
      guard let http = response as? HTTPURLResponse else { throw FirebaseError.badResponse }
      lastStatus = http.statusCode
      guard (200..<300).contains(http.statusCode) else { continue }
      if let value = try? JSONSerialization.jsonObject(with: data), let found = findKey(value) {
        key = found
        break
      }
      // String fallback
      if let decoded = try? JSONDecoder().decode(String.self, from: data) {
        let candidate = decoded.trimmingCharacters(in: .whitespacesAndNewlines)
        if candidate.hasPrefix("sk-") {
          key = candidate
          break
        }
      }
      if let raw = String(data: data, encoding: .utf8) {
        let candidate = raw.trimmingCharacters(in: CharacterSet(charactersIn: "\" \n\r\t"))
        if candidate.hasPrefix("sk-") {
          key = candidate
          break
        }
      }
    }
    if key == nil && lastStatus == 401 {
      throw FirebaseError.api(
        "Firebase denied the configuration read. Check the published Realtime Database rules.")
    }
    guard let key, key.hasPrefix("sk-") else {
      throw FirebaseError.api(
        "Firebase returned configuration data (HTTP \(lastStatus), \(payloadBytes) bytes) but no OpenAI key was found at AIChat bot."
      )
    }
    return key
  }

  private func historyURL(_ user: Session, id: UUID? = nil) throws -> URL {
    guard let base = URL(string: AppConfiguration.firebaseDatabaseURL) else {
      throw FirebaseError.notConfigured
    }
    let path = "users/\(user.userID)/history" + (id.map { "/\($0.uuidString)" } ?? "") + ".json"
    var parts = URLComponents(
      url: base.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
    parts.queryItems = [URLQueryItem(name: "auth", value: user.token)]
    guard let url = parts.url else { throw FirebaseError.notConfigured }
    return url
  }

  func fetch() async throws -> [SavedChat] {
    let user = try await authenticate()
    let values = try await json(URLRequest(url: historyURL(user)))
    return values.values.compactMap { value in
      guard let item = value as? [String: Any],
        let data = try? JSONSerialization.data(withJSONObject: item)
      else { return nil }
      return try? JSONDecoder().decode(SavedChat.self, from: data)
    }.sorted { $0.date > $1.date }
  }

  // Live sync
  func changes() async throws -> AsyncThrowingStream<Void, Error> {
    let user = try await authenticate()
    var request = URLRequest(url: try historyURL(user))
    request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
    request.timeoutInterval = 3600
    let (bytes, response) = try await URLSession.shared.bytes(for: request)
    guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
      throw FirebaseError.api("Could not open Firebase live updates.")
    }
    return AsyncThrowingStream { continuation in
      let listener = Task {
        do {
          for try await line in bytes.lines {
            if Task.isCancelled { break }
            if line == "event: put" || line == "event: patch" { continuation.yield(()) }
            if line == "event: auth_revoked" {
              continuation.finish(throwing: FirebaseError.api("Firebase session expired."))
              return
            }
          }
          continuation.finish()
        } catch { continuation.finish(throwing: error) }
      }
      continuation.onTermination = { _ in listener.cancel() }
    }
  }

  func save(_ chat: SavedChat) async throws {
    let user = try await authenticate()
    var request = URLRequest(url: try historyURL(user, id: chat.id))
    request.httpMethod = "PUT"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(chat)
    _ = try await json(request)
  }

  func clear() async throws {
    let user = try await authenticate()
    var request = URLRequest(url: try historyURL(user))
    request.httpMethod = "DELETE"
    _ = try await json(request)
  }

  private func json(_ request: URLRequest) async throws -> [String: Any] {
    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse else { throw FirebaseError.badResponse }
    guard (200..<300).contains(http.statusCode) else {
      let payload = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
      let error = payload?["error"]
      let code = (error as? [String: Any])?["message"] as? String
      let detail = code ?? (error as? String) ?? "Unknown Firebase error."
      if request.url?.path.hasSuffix("accounts:signUp") == true,
        detail == "OPERATION_NOT_ALLOWED"
      {
        throw FirebaseError.api(
          "Anonymous sign-in is disabled. In Firebase Console, enable Authentication → Sign-in method → Anonymous, then try again."
        )
      }
      if request.url?.path.hasSuffix("accounts:signUp") == true,
        detail == "CONFIGURATION_NOT_FOUND"
      {
        throw FirebaseError.api(
          "Firebase Authentication is not configured for project ai-chatbot-ask-ai-bot. In Firebase Console, open Authentication, finish Get started, then enable Anonymous sign-in."
        )
      }
      throw FirebaseError.api("Firebase HTTP \(http.statusCode): \(detail)")
    }
    if data == Data("null".utf8) { return [:] }
    return (try JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
  }

  private func readRefreshToken() -> String? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: Bundle.main.bundleIdentifier ?? "DavAIChatBot",
      kSecAttrAccount as String: keychainAccount,
      kSecReturnData as String: true,
    ]
    var result: CFTypeRef?
    guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
      let data = result as? Data
    else { return nil }
    return String(data: data, encoding: .utf8)
  }

  private func saveRefreshToken(_ token: String) {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: Bundle.main.bundleIdentifier ?? "DavAIChatBot",
      kSecAttrAccount as String: keychainAccount,
    ]
    SecItemDelete(query as CFDictionary)
    var item = query
    item[kSecValueData as String] = Data(token.utf8)
    SecItemAdd(item as CFDictionary, nil)
  }

  private func deleteRefreshToken() {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: Bundle.main.bundleIdentifier ?? "DavAIChatBot",
      kSecAttrAccount as String: keychainAccount,
    ]
    SecItemDelete(query as CFDictionary)
  }
}
