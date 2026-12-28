import Foundation

enum AIProxyService {
  static func send(_ body: [String: Any], timeout: TimeInterval = 60) async throws -> (String, Int)
  {
    let response = try await request(body, timeout: timeout)
    guard let content = response["content"] as? String else { throw ChatError.badResponse }
    return (
      content.trimmingCharacters(in: .whitespacesAndNewlines), response["tokens"] as? Int ?? 0
    )
  }

  static func checkStatus() async throws {
    _ = try await FirebaseHistoryService.shared.openAIKey()
  }

  private static func request(_ body: [String: Any], timeout: TimeInterval) async throws -> [String:
    Any]
  {
    let key: String
    do {
      key = try await FirebaseHistoryService.shared.openAIKey()
    } catch let error as LocalizedError {
      throw ChatError.api(error.errorDescription ?? "Could not read the OpenAI key from Firebase.")
    }
    if body["operation"] as? String == "status" { return ["ready": true] }

    guard let operation = body["operation"] as? String else { throw ChatError.badResponse }
    let messages: [[String: Any]]
    let maxTokens: Int
    if operation == "chat" {
      guard let supplied = body["messages"] as? [[String: String]] else {
        throw ChatError.badResponse
      }
      messages = supplied.map { ["role": $0["role"] ?? "user", "content": $0["content"] ?? ""] }
      maxTokens = min(1600, max(1, body["maxTokens"] as? Int ?? 800))
    } else if operation == "coin", let front = body["front"] as? String {
      let prompt =
        "Identify the coin from its design, not surrounding app UI. Inspect the complete visible coin carefully: read all scripts, numerals, dates, denomination, symbols, portraits and landmarks; use distinctive design and inscriptions to give the most likely country and coin type even if some text is blurry. Never confuse a commemorative date with a mint year. If exact year is unreadable, say Not visible; if exact issue is uncertain, name the likely type and explain uncertainty in about. Give established typical specifications only when the coin type is confidently identified, label them Typical, and never claim measurements from an image. Give face value when identified; say Collector value unknown unless reliable market evidence was supplied. Describe only the photographed side; mark the other side not photographed unless a second image is provided. Return ONLY JSON with string keys country, denomination, year, issued, inCirculation, metal, composition, weight, diameter, shape, edge, value, mint, obverse, reverse, about and numeric confidence from 0 to 1. Use Unknown only for genuinely unconfirmed fields."
      var content: [[String: Any]] = [
        ["type": "text", "text": prompt],
        [
          "type": "image_url",
          "image_url": ["url": "data:image/jpeg;base64,\(front)", "detail": "high"],
        ],
      ]
      if let back = body["back"] as? String {
        content.append([
          "type": "image_url",
          "image_url": ["url": "data:image/jpeg;base64,\(back)", "detail": "high"],
        ])
      }
      messages = [["role": "user", "content": content]]
      maxTokens = 1400
    } else {
      throw ChatError.badResponse
    }

    guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
      throw ChatError.badResponse
    }
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.timeoutInterval = timeout
    request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    var payload: [String: Any] = [
      "model": "gpt-4o",
      "messages": messages,
      "max_tokens": maxTokens,
      "temperature": operation == "coin" ? 0.2 : 0.7,
    ]
    if operation == "coin" { payload["response_format"] = ["type": "json_object"] }
    request.httpBody = try JSONSerialization.data(withJSONObject: payload)

    let data: Data
    let response: URLResponse
    do {
      (data, response) = try await URLSession.shared.data(for: request)
    } catch {
      throw ChatError.api(
        "Could not connect to the AI service. Check your internet connection and try again. \(error.localizedDescription)"
      )
    }
    guard let http = response as? HTTPURLResponse else { throw ChatError.badResponse }
    let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    if let message = json?["error"] as? String { throw ChatError.api(message) }
    guard (200..<300).contains(http.statusCode) else {
      throw ChatError.api("OpenAI returned HTTP \(http.statusCode).")
    }
    guard let json, let choice = (json["choices"] as? [[String: Any]])?.first,
      let message = choice["message"] as? [String: Any],
      let content = message["content"] as? String
    else { throw ChatError.badResponse }
    return [
      "content": content, "tokens": (json["usage"] as? [String: Any])?["total_tokens"] as? Int ?? 0,
    ]
  }
}
