import AppKit
import SwiftUI

struct PDFScannerView: View {
  @EnvironmentObject var state: AppState
  @EnvironmentObject var vm: PDFScannerViewModel
  @State private var asking = false

  var body: some View {
    if asking {
      PDFAskQuestionsView(isShowing: $asking)
    } else {
      VStack(alignment: .leading, spacing: 20) {
        HStack {
          BackButton("Back to Tools") { state.menu = .tools }
          TabHeader(
            icon: "doc.text.fill", title: "PDF Scanner",
            subtitle: "Upload a PDF. AI reads it and gives a summary.", assetName: "PdfIcon")
          Spacer()
        }
        if vm.isProcessed {
          HStack(spacing: 18) {
            Image(systemName: "doc.text.fill").font(.system(size: 36)).foregroundColor(.appPurple)
              .frame(width: 84, height: 84).background(Color.appPurpleSoft)
              .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
              Text(vm.pdfTitle).font(.system(size: 20, weight: .bold)).foregroundColor(.appInk)
              Text("\(vm.fileSizeText)  •  \(vm.pageCount) pages  •  Uploaded just now")
                .font(.system(size: 14)).foregroundColor(.appMuted)
              HStack(spacing: 6) {
                if vm.isWorking {
                  ProgressView().controlSize(.small)
                } else {
                  Image(systemName: vm.summary.isEmpty ? "doc.text" : "checkmark.circle.fill")
                    .foregroundColor(vm.summary.isEmpty ? .appPurple : .appGreen)
                }
                Text(
                  vm.isWorking
                    ? "Reading document..."
                    : (vm.summary.isEmpty ? "Text extracted" : "Summary ready")
                )
                .font(.system(size: 14, weight: .medium)).foregroundColor(.appInk)
              }
            }
            Spacer()
            Button {
              vm.openPDF()
            } label: {
              HStack(spacing: 8) {
                Image(systemName: "eye.fill")
                Text("View PDF")
              }
              .font(.system(size: 14, weight: .semibold)).foregroundColor(.appPurple)
              .padding(.horizontal, 20).frame(height: 44).background(Color.appPurpleSoft).clipShape(
                Capsule())
            }
            .buttonStyle(.plain)
          }
          .padding(24).appCard()
          VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
              Image(systemName: "sparkles").foregroundColor(.appPurple)
              Text("AI Summary").font(.system(size: 18, weight: .bold)).foregroundColor(.appPurple)
            }
            HStack(alignment: .top, spacing: 16) {
              Image(systemName: "doc.text").font(.system(size: 28)).foregroundColor(.appPurple)
                .frame(width: 72, height: 72).background(Color.appPurpleSoft)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
              if vm.isWorking && vm.summary.isEmpty {
                ProgressView("Reading PDF...")
              } else {
                Text(vm.summary.isEmpty ? "Summary will appear here." : vm.summary)
                  .font(.system(size: 16)).foregroundColor(.appInk)
                  .textSelection(.enabled)
              }
            }
            .padding(20).background(Color.appPurpleSoft.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
          }
          .padding(24).appCard()
        } else {
          VStack(spacing: 16) {
            if vm.isWorking {
              ProgressView("Reading PDF pages...")
            } else {
              Image(systemName: "doc.badge.plus").font(.system(size: 44)).foregroundColor(
                .appPurple)
              Text("No PDF yet").font(.system(size: 18, weight: .bold)).foregroundColor(.appInk)
              Text("Upload a PDF to get a summary and ask questions about it.")
                .font(.system(size: 14)).foregroundColor(.appMuted)
            }
          }
          .frame(maxWidth: .infinity).padding(40).appCard()
        }
        if let error = vm.errorMessage {
          HStack {
            Text(error).font(.system(size: 14)).foregroundColor(.red)
            if vm.hasExtractedText && vm.isProcessed && vm.summary.isEmpty {
              Button("Retry Summary") { vm.summarize() }
            }
          }
        }
        HStack(spacing: 16) {
          Button {
            vm.pickPDF()
          } label: {
            HStack(spacing: 8) {
              Image(systemName: "icloud.and.arrow.up")
              Text("Upload PDF")
            }
            .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
            .padding(.horizontal, 28).frame(height: 54).background(Color.appInk).clipShape(
              Capsule())
          }
          .buttonStyle(.plain)
          Button {
            asking = true
          } label: {
            HStack(spacing: 8) {
              Image(systemName: "arrow.down")
              Text("Ask Questions")
            }
            .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
            .padding(.horizontal, 28).frame(height: 54).background(AppTheme.mainGradient).clipShape(
              Capsule())
          }
          .buttonStyle(.plain).disabled(!vm.hasExtractedText || vm.isWorking)
          if !vm.summary.isEmpty {
            Button {
              vm.exportSummary()
            } label: {
              Label("Export Summary", systemImage: "square.and.arrow.down")
                .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                .padding(.horizontal, 22).frame(height: 54)
                .background(AppTheme.mainGradient).clipShape(Capsule())
            }
            .buttonStyle(.plain)
            Button {
              NSPasteboard.general.clearContents()
              NSPasteboard.general.setString(vm.summary, forType: .string)
            } label: {
              HStack(spacing: 8) {
                Image(systemName: "doc.on.doc")
                Text("Copy Summary")
              }
              .font(.system(size: 15, weight: .semibold)).foregroundColor(.appPurple)
              .padding(.horizontal, 28).frame(height: 54)
              .overlay(Capsule().stroke(Color.appPurple.opacity(0.3), lineWidth: 1))
            }
            .buttonStyle(.plain)
          }
        }
        Spacer()
      }
      .padding(.horizontal, 40).padding(.top, 36).padding(.bottom, 24)
    }
  }
}
