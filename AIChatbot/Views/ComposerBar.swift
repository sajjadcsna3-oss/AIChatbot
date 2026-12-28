import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ComposerBar: View {
  @EnvironmentObject var chatVM: ChatViewModel
  @State private var text = ""
  @State private var attachmentName: String?
  @State private var attachmentText: String?
  @State private var attachmentError: String?
  @State private var isReadingAttachment = false
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      if let name = attachmentName {
        HStack {
          Image(systemName: "paperclip")
          Text(name).lineLimit(1)
          Button {
            attachmentName = nil
            attachmentText = nil
          } label: {
            Image(systemName: "xmark.circle.fill")
          }.buttonStyle(.plain)
        }
        .font(.system(size: 12)).foregroundColor(.appPurple)
      }
      if isReadingAttachment { ProgressView("Reading attachment...").controlSize(.small) }
      if let error = attachmentError { Text(error).font(.system(size: 12)).foregroundColor(.red) }
      HStack(spacing: 12) {
        Button {
          chooseAttachment()
        } label: {
          Image(systemName: "paperclip").font(.system(size: 18)).foregroundColor(.appPurple)
            .frame(width: 44, height: 44).background(Color.appPurpleSoft).clipShape(Circle())
        }
        .buttonStyle(.plain)
        TextField("Message the assistant...", text: $text)
          .textFieldStyle(.plain).font(.system(size: 16)).onSubmit(submit)
        Button(action: submit) {
          HStack(spacing: 8) {
            Image(systemName: "paperplane.fill")
            Text("Send").fontWeight(.semibold)
          }
          .foregroundColor(.white).padding(.horizontal, 26).frame(height: 46)
          .background(AppTheme.mainGradient).clipShape(Capsule())
          .opacity(chatVM.isSending ? 0.5 : 1)
        }
        .buttonStyle(.plain).disabled(chatVM.isSending || isReadingAttachment)
      }
      .padding(.horizontal, 12).frame(height: 66)
      .background(Color.appSurface.opacity(0.92)).clipShape(Capsule())
      .shadow(color: Color.appPurple.opacity(0.10), radius: 14, y: 6)
    }
  }

  private func submit() {
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || attachmentText != nil,
      !chatVM.isSending, !isReadingAttachment
    else { return }
    let prompt = text.isEmpty ? "Summarize this attachment." : text
    if let attachmentText, let attachmentName {
      chatVM.send("\(prompt)\n\nAttachment: \(attachmentName)\n\(attachmentText)")
    } else {
      chatVM.send(prompt)
    }
    text = ""
    attachmentName = nil
    attachmentText = nil
  }

  private func chooseAttachment() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.pdf, .plainText, .png, .jpeg, .heic]
    panel.begin { response in
      guard response == .OK, let url = panel.url else { return }
      Task { @MainActor in
        isReadingAttachment = true
        attachmentError = nil
        let extracted: String
        if url.pathExtension.lowercased() == "pdf" {
          extracted = await PDFService.extractTextWithOCR(from: url)
        } else if ["png", "jpg", "jpeg", "heic"].contains(url.pathExtension.lowercased()) {
          extracted = await OCRService.recognizeText(in: url) ?? ""
        } else {
          extracted = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        }
        if extracted.isEmpty {
          attachmentError = "No readable text found in \(url.lastPathComponent)."
        } else {
          attachmentName = url.lastPathComponent
          attachmentText = String(extracted.prefix(12_000))
        }
        isReadingAttachment = false
      }
    }
  }
}
