import AppKit
import SwiftUI

struct PDFAskQuestionsView: View {
  @EnvironmentObject var vm: PDFScannerViewModel
  @Binding var isShowing: Bool
  @State private var text = ""

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        TabHeader(
          icon: "doc.text.fill", title: "PDF Scanner • Ask Questions",
          subtitle: "Ask anything about your PDF document.", assetName: "PdfIcon")
        Spacer()
        Button {
          isShowing = false
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "chevron.left")
            Text("Back to Summary")
          }
          .font(.system(size: 14, weight: .semibold)).foregroundColor(.appPurple)
          .padding(.horizontal, 20).frame(height: 44).background(Color.appPurpleSoft).clipShape(
            Capsule())
        }
        .buttonStyle(.plain)
        Button("Open PDF") { vm.openPDF() }
          .buttonStyle(.plain).foregroundColor(.appPurple)
      }
      .padding(.horizontal, 40).padding(.top, 36)
      ScrollView {
        VStack(spacing: 18) {
          ForEach(vm.questions) { q in
            if q.isUser {
              HStack(spacing: 14) {
                Image(systemName: "person.fill").font(.system(size: 20)).foregroundColor(.appPurple)
                  .frame(width: 52, height: 52).background(Color.appPurpleSoft).clipShape(Circle())
                Text("You: \(q.text)").font(.system(size: 16, weight: .medium)).foregroundColor(
                  .appInk
                )
                .padding(.horizontal, 24).padding(.vertical, 18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.appSurface.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
              }
            } else {
              HStack(alignment: .top, spacing: 14) {
                RobotAvatar(size: 52)
                VStack(alignment: .leading, spacing: 10) {
                  Text("AI").font(.system(size: 15, weight: .semibold)).foregroundColor(.appPurple)
                  Text(q.text).font(.system(size: 16)).foregroundColor(.appInk).textSelection(
                    .enabled)
                  HStack(spacing: 12) {
                    PillAction(icon: "doc.on.doc", title: "Copy") {
                      NSPasteboard.general.clearContents()
                      NSPasteboard.general.setString(q.text, forType: .string)
                    }
                    if q.id == vm.questions.last?.id {
                      PillAction(icon: "arrow.clockwise", title: "Regenerate") {
                        vm.regenerateLastAnswer()
                      }
                    }
                  }
                }
                .padding(20).frame(maxWidth: .infinity, alignment: .leading).appCard()
              }
            }
          }
          if vm.questions.isEmpty {
            Text("Try: “What is the payment term?” or “Can I cancel early?”")
              .font(.system(size: 15)).foregroundColor(.appMuted)
              .frame(maxWidth: .infinity, alignment: .leading)
          }
          if vm.isWorking { ProgressView("Thinking...") }
          if let error = vm.errorMessage { Text(error).foregroundColor(.red) }
        }
        .padding(.horizontal, 40).padding(.vertical, 18)
      }
      HStack(spacing: 12) {
        Image(systemName: "paperclip").font(.system(size: 18)).foregroundColor(.appPurple)
          .frame(width: 44, height: 44).background(Color.appPurpleSoft).clipShape(Circle())
        TextField("Ask a question about this PDF...", text: $text)
          .textFieldStyle(.plain).font(.system(size: 16)).onSubmit(submit)
        Button(action: submit) {
          HStack(spacing: 8) {
            Image(systemName: "paperplane.fill")
            Text("Send").fontWeight(.semibold)
          }
          .foregroundColor(.white).padding(.horizontal, 26).frame(height: 46)
          .background(AppTheme.mainGradient).clipShape(Capsule())
        }
        .buttonStyle(.plain).disabled(vm.isWorking)
      }
      .padding(.horizontal, 12).frame(height: 66)
      .background(Color.appSurface.opacity(0.92)).clipShape(Capsule())
      .shadow(color: Color.appPurple.opacity(0.10), radius: 14, y: 6)
      .padding(.horizontal, 40).padding(.bottom, 24)
    }
  }

  private func submit() {
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
    vm.ask(text)
    text = ""
  }
}
