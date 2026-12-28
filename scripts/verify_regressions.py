#!/usr/bin/env python3
"""Offline regression checks against production Swift functions on a booted simulator.

Usage: python3 scripts/verify_regressions.py SIMULATOR_UDID
The AI transport is mocked; no Firebase calls or user conversations are modified.
"""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
source = (root / "AIChatbot/ViewModels/AppServices.swift").read_text()
document = (root / "AIChatbot/Services/DocumentContent.swift").read_text()
models = source[source.index("struct ChatMessage:"):source.index("enum AppError:")]
pdf = source[source.index("enum PDFService {"):source.index("\n@MainActor\nfinal class SubscriptionStore")]
usage = source[source.index("    private func recordUsage("):source.index("    func exportPDF(")]
questions = source[source.index("    func askPDF("):source.index("    func scanCoin(")]

support = r'''
struct AIResponse { let text: String; let totalTokens: Int }
enum TestError: Error { case unavailable }
@MainActor enum AIService {
    static var pending: [String: CheckedContinuation<AIResponse, Error>] = [:]
    static var lastContext = ""
    static func call(kind: String, prompt: String, context: String = "") async throws -> AIResponse {
        lastContext = context
        return try await withCheckedThrowingContinuation { pending[prompt] = $0 }
    }
    static func answer(_ question: String, _ text: String) {
        pending.removeValue(forKey: question)!.resume(returning: AIResponse(text: text, totalTokens: 17))
    }
}
@MainActor final class RegressionStore {
    var pdf: PDFRecord? = PDFRecord(name: "A.pdf", pages: 1, text: "Source text", summary: "Preview")
    var isBusy = false
    var pdfFailure: ChatFailure?
    var aiStatus = "Ready"
    var apiCalls = 0
    var tokensUsed = 0
    var usageCount = 0
    func userFacingAIError(_ error: Error) -> String { "Request failed" }
'''
tests = r'''
@main struct RegressionChecks {
    @MainActor static func check(_ condition: @autoclosure () -> Bool, _ name: String) {
        precondition(condition(), name)
        print("PASS: " + name)
    }
    @MainActor static func waitFor(_ question: String) async {
        while AIService.pending[question] == nil { await Task.yield() }
    }
    @MainActor static func main() async throws {
        let words = Array(repeating: "This is a long paragraph used to verify that every word is exported correctly.", count: 350).joined(separator: " ")
        let output = PDFService.exportText(words, title: "Export check")!
        let pdf = PDFDocument(url: output)!
        let readBack = pdf.string ?? ""
        check(readBack.split(whereSeparator: { $0.isWhitespace }).count >= words.split(separator: " ").count, "Long paragraph survives PDF pagination (4,900 words)")
        check(pdf.pageCount > 2, "Long export spans enough pages")
        let plain = "English and اردو text\nSecond line"
        let plainURL = try PDFService.exportPlainText(plain)
        let plainReadBack = try String(contentsOf: plainURL, encoding: .utf8)
        check(plainURL.pathExtension == "txt" && plainReadBack == plain, "PDF-to-text output uses UTF-8 .txt")
        let full = String(repeating: "A", count: 25_000) + " FINAL_SECTION_123 اردو"
        let context = DocumentContent.context(full, name: "long.txt")
        check(context.contains("FINAL_SECTION_123 اردو") && context.contains("[Section 7 of 7]"), "Document sections retain the end of long files")
        do {
            try DocumentContent.validateText(String(repeating: "x", count: 100_001))
            preconditionFailure("Oversized document was accepted")
        } catch DocumentContent.ReadError.textTooLong { print("PASS: Oversized documents report an explicit limit") }
        check(DocumentContent.appendingDictation("new words", to: "Typed draft") == "Typed draft new words", "Dictation preserves typed draft")
        check(DocumentContent.appendingDictation("", to: "Typed draft") == "Typed draft", "Empty dictation preserves draft")
        let original = ChatMessage(role: "user", text: "Legacy message")
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ChatMessage.self, from: encoded)
        check(decoded.attachment == nil && decoded.text == original.text, "Existing messages decode without attachments")
        let attached = ChatMessage(role: "user", text: "Read this", attachment: ChatAttachment(name: "long.txt", text: full))
        let roundTrip = try JSONDecoder().decode(ChatMessage.self, from: JSONEncoder().encode(attached))
        check(roundTrip.attachment?.text == full, "Attachment text survives history persistence")

        let store = RegressionStore()
        let first = Task { await store.askPDF("First") }
        await waitFor("First")
        await store.askPDF("Second")
        check(store.pdf!.questions.count == 1 && AIService.pending.count == 1, "Concurrent PDF send is blocked before adding a message")
        AIService.answer("First", "First answer")
        await first.value
        let second = Task { await store.askPDF("Second") }
        await waitFor("Second")
        AIService.answer("Second", "Second answer")
        await second.value
        check(store.pdf!.questions.map(\.text) == ["First", "First answer", "Second", "Second answer"], "Sequential PDF replies retain all four messages")
        check(store.tokensUsed == 34 && store.usageCount == 2, "Usage uses provider token metadata and counts completed tools")
        check(UserDefaults.standard.integer(forKey: "lumina.toolsRun.v2") == 2, "Tool count is persisted")

        let replacement = RegressionStore()
        let pending = Task { await replacement.askPDF("Old question") }
        await waitFor("Old question")
        replacement.pdf = PDFRecord(name: "B.pdf", pages: 1, text: "New document", summary: "B")
        AIService.answer("Old question", "Old answer")
        await pending.value
        check(replacement.pdf!.name == "B.pdf" && replacement.pdf!.questions.isEmpty, "Stale response cannot overwrite replacement PDF")

        let retry = RegressionStore()
        let failed = Task { await retry.askPDF("Retry me") }
        await waitFor("Retry me")
        AIService.pending.removeValue(forKey: "Retry me")!.resume(throwing: TestError.unavailable)
        await failed.value
        check(retry.pdfFailure != nil && !retry.isBusy, "Failed PDF request exposes retry and releases busy state")
        let retried = Task { await retry.retryPDF() }
        await waitFor("Retry me")
        AIService.answer("Retry me", "Recovered")
        await retried.value
        check(retry.pdf!.questions.map(\.text) == ["Retry me", "Recovered"] && retry.pdfFailure == nil, "Retry does not duplicate the user question")

        let mixedURL = FileManager.default.temporaryDirectory.appendingPathComponent("mixed-\(UUID().uuidString).pdf")
        let page = CGRect(x: 0, y: 0, width: 600, height: 800)
        let image = UIGraphicsImageRenderer(size: page.size).image { c in
            UIColor.white.setFill(); c.fill(page)
            ("SECOND PAGE INVOICE 450" as NSString).draw(at: CGPoint(x: 30, y: 60), withAttributes: [.font: UIFont.systemFont(ofSize: 28), .foregroundColor: UIColor.black])
        }
        try UIGraphicsPDFRenderer(bounds: page).writePDF(to: mixedURL) { c in
            c.beginPage()
            ("Selectable first page" as NSString).draw(at: CGPoint(x: 30, y: 60), withAttributes: [.font: UIFont.systemFont(ofSize: 28)])
            c.beginPage(); image.draw(in: page)
        }
        let mixed = try await PDFService.readDocument(from: mixedURL)
        check(mixed.pages == 2 && mixed.text.contains("Selectable first page") && mixed.text.contains("INVOICE 450"), "Mixed PDF keeps selectable text and OCRs scanned pages")
        print("All offline regression checks passed.")
    }
}
'''

if len(sys.argv) != 2:
    raise SystemExit(__doc__)
with tempfile.TemporaryDirectory(prefix="aichatbot-regression-") as temp:
    temp = Path(temp)
    swift = temp / "RegressionChecks.swift"
    swift.write_text("import Foundation\nimport UIKit\nimport PDFKit\nimport Vision\nimport CoreText\n" + document + models + pdf + support + usage + questions + "\n}\n" + tests)
    sdk = subprocess.check_output(["xcrun", "--sdk", "iphonesimulator", "--show-sdk-path"], text=True).strip()
    compiler = subprocess.check_output(["xcrun", "--find", "swiftc"], text=True).strip()
    binary = temp / "regression-checks"
    subprocess.run([compiler, "-parse-as-library", "-sdk", sdk, "-target", "arm64-apple-ios17.0-simulator", "-module-cache-path", str(temp / "modules"), str(swift), "-o", str(binary)], check=True)
    env = dict(os.environ, SIMCTL_CHILD_TMPDIR="/tmp")
    subprocess.run(["xcrun", "simctl", "spawn", sys.argv[1], str(binary)], env=env, check=True, timeout=90)
