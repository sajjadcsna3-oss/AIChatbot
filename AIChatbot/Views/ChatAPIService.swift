import Foundation

enum ChatAPIService {
  static let commonTranslationLanguages = [
    "English", "Urdu", "Arabic", "Spanish", "French", "German", "Chinese", "Hindi", "Turkish",
    "Persian",
    "Portuguese", "Russian", "Japanese", "Korean", "Italian", "Bengali", "Dutch", "Indonesian",
    "Vietnamese", "Thai",
    "Polish", "Ukrainian", "Romanian", "Greek", "Hebrew", "Malay", "Swahili", "Tamil", "Telugu",
    "Punjabi",
    "Marathi", "Gujarati", "Kannada", "Malayalam", "Nepali", "Sinhala", "Pashto", "Dari", "Hausa",
    "Yoruba",
  ]

  static func reply(
    history: [ChatMessage],
    systemPrompt: String? = nil,
    maxTokens: Int = 800
  ) async throws -> String {
    var messages: [[String: String]] = []
    if let systemPrompt {
      messages.append(["role": "system", "content": systemPrompt])
    }
    for m in history.suffix(20) {
      messages.append(["role": m.isUser ? "user" : "assistant", "content": m.text])
    }
    let (content, tokens) = try await AIProxyService.send([
      "operation": "chat",
      "messages": messages,
      "maxTokens": maxTokens,
    ])
    NotificationCenter.default.post(
      name: .apiUsageRecorded, object: nil, userInfo: ["tokens": tokens])
    return content
  }

  static func summarize(_ text: String) async throws -> String {
    let sections = split(text)
    var summaries: [String] = []
    for section in sections {
      summaries.append(
        try await reply(
          history: [
            ChatMessage(
              isUser: true, text: "Summarize this section in short bullet points:\n\n\(section)")
          ],
          systemPrompt: "Summarize only the supplied text. Preserve important facts and numbers.",
          maxTokens: 500
        ))
    }
    if summaries.count == 1 { return summaries[0] }
    return try await summarize(summaries.joined(separator: "\n\n"))
  }

  static func translate(_ text: String, to target: String) async throws -> String {
    let cleanTarget = target.trimmingCharacters(in: .whitespacesAndNewlines)
    guard commonTranslationLanguages.contains(cleanTarget) else {
      throw NSError(
        domain: "Translator", code: 1,
        userInfo: [NSLocalizedDescriptionKey: "Choose a supported translation language."])
    }
    var output: [String] = []
    for section in split(text) {
      output.append(
        try await reply(
          history: [
            ChatMessage(
              isUser: true,
              text:
                "Translate this to \(cleanTarget). Preserve the meaning, line breaks, names, and numbers. Return only the translation:\n\n\(section)"
            )
          ],
          systemPrompt:
            "You are a careful professional translator. Translate only into the requested language. Preserve meaning, tone, names, numbers, formatting, and line breaks. Return only the translation.",
          maxTokens: 1600
        ))
    }
    return output.joined(separator: "\n")
  }

  static func fixGrammar(_ text: String) async throws -> String {
    var output: [String] = []
    for section in split(text) {
      output.append(
        try await reply(
          history: [
            ChatMessage(
              isUser: true,
              text:
                "Fix the grammar and improve this writing. Return only the corrected text:\n\n\(section)"
            )
          ],
          systemPrompt: "You are a grammar editor. Return only the corrected text.",
          maxTokens: 1600
        ))
    }
    return output.joined(separator: "\n")
  }

  static func answer(_ question: String, from document: String) async throws -> String {
    var answers: [String] = []
    for section in split(document) {
      let answer = try await reply(
        history: [ChatMessage(isUser: true, text: question)],
        systemPrompt:
          "Answer only from this document section. If it does not contain the answer, reply exactly NO_EVIDENCE.\n\n\(section)",
        maxTokens: 500
      )
      if !answer.uppercased().hasPrefix("NO_EVIDENCE") { answers.append(answer) }
    }
    guard !answers.isEmpty else { return "I could not find that information in this PDF." }
    if answers.count == 1 { return answers[0] }
    return try await reply(
      history: [
        ChatMessage(
          isUser: true,
          text: "Question: \(question)\n\nEvidence:\n\(answers.joined(separator: "\n"))")
      ],
      systemPrompt:
        "Combine the evidence into one concise answer. Do not add facts not in the evidence.",
      maxTokens: 600
    )
  }

  private static func split(_ text: String, size: Int = 6000) -> [String] {
    guard !text.isEmpty else { return [""] }
    var parts: [String] = []
    var start = text.startIndex
    while start < text.endIndex {
      let end = text.index(start, offsetBy: size, limitedBy: text.endIndex) ?? text.endIndex
      parts.append(String(text[start..<end]))
      start = end
    }
    return parts
  }
}
