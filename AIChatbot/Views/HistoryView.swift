import SwiftUI

struct HistoryView: View {
  @EnvironmentObject var historyVM: HistoryViewModel
  @State private var selectedChat: SavedChat?
  @State private var confirmClear = false
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        HStack {
          TabHeader(
            icon: "clock.arrow.circlepath", title: "History • Saved Chats",
            subtitle: "View and manage your previous conversations.")
          Spacer()
          Button {
            confirmClear = true
          } label: {
            HStack(spacing: 8) {
              Image(systemName: "trash")
              Text("Clear History")
            }
            .font(.system(size: 14, weight: .semibold)).foregroundColor(.appPurple)
            .padding(.horizontal, 20).frame(height: 44).background(Color.appPurpleSoft).clipShape(
              Capsule())
          }
          .buttonStyle(.plain)
          .disabled(historyVM.savedChats.isEmpty)
        }
        if historyVM.isSyncing { ProgressView("Syncing history...").controlSize(.small) }
        if let error = historyVM.syncError {
          Text("Saved on this Mac. Firebase sync: \(error)")
            .font(.system(size: 12)).foregroundColor(.orange)
        }
        TextField("Search saved chats...", text: $historyVM.searchText)
          .textFieldStyle(.plain).font(.system(size: 15))
          .padding(.horizontal, 18).frame(height: 52)
          .background(Color.appSurface.opacity(0.9)).clipShape(Capsule())
          .shadow(color: Color.appPurple.opacity(0.08), radius: 8, y: 4)
        if historyVM.filteredSavedChats.isEmpty {
          Text(
            historyVM.savedChats.isEmpty
              ? "No saved activity yet. Your chats and tool results will appear here."
              : "No matches found."
          )
          .font(.system(size: 15)).foregroundColor(.appMuted)
          .frame(maxWidth: .infinity, minHeight: 180).appCard()
        }
        ForEach(historyVM.filteredSavedChats) { chat in
          Button {
            selectedChat = chat
          } label: {
            HStack(spacing: 16) {
              Image(systemName: "ellipsis.bubble.fill").foregroundColor(.appPurple)
                .frame(width: 56, height: 56).background(Color.appPurpleSoft)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
              VStack(alignment: .leading, spacing: 4) {
                Text(chat.title).font(.system(size: 17, weight: .semibold)).foregroundColor(.appInk)
                HStack(spacing: 8) {
                  Text("Saved").font(.system(size: 12)).foregroundColor(.appPurple)
                  Text("•").foregroundColor(.appMuted)
                  Text(chat.relativeDate).font(.system(size: 12)).foregroundColor(.appMuted)
                  Text("•").foregroundColor(.appMuted)
                  Text(chat.source).font(.system(size: 12)).foregroundColor(.appMuted)
                }
              }
              Spacer()
              Image(systemName: "chevron.right").foregroundColor(.appPurple)
            }
            .padding(18).appCard()
          }
          .buttonStyle(.plain)
        }
        Button {
          historyVM.exportAllAsPDF()
        } label: {
          HStack(spacing: 8) {
            Image(systemName: "arrow.down")
            Text("Export all as PDF")
          }
          .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
          .padding(.horizontal, 28).frame(height: 52).background(Color.appInk).clipShape(Capsule())
        }
        .buttonStyle(.plain).disabled(historyVM.savedChats.isEmpty)
        Spacer()
      }
      .padding(.horizontal, 40).padding(.top, 36).padding(.bottom, 24)
    }
    .sheet(item: $selectedChat) { chat in
      HistoryDetailSheet(chat: chat)
    }
    .confirmationDialog("Delete all saved history?", isPresented: $confirmClear) {
      Button("Delete History", role: .destructive) { historyVM.clearAll() }
    }
  }
}

private struct HistoryDetailSheet: View {
  @Environment(\.dismiss) private var dismiss
  let chat: SavedChat

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        BackButton("Back to History") { dismiss() }
        Spacer()
      }
      .padding(.bottom, 18)

      ScrollView {
        VStack(alignment: .leading, spacing: 16) {
          Text(chat.title).font(.system(size: 24, weight: .bold))
          Text("\(chat.source) • \(chat.date.formatted())").foregroundColor(.appMuted)
          if let messages = chat.messages {
            ForEach(messages) { message in
              Text(message.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding().background(message.isUser ? Color.appPurpleSoft : Color.appSurface)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
          } else if let coin = chat.coin {
            DetailRow(icon: "globe", label: "Country", value: coin.country)
            DetailRow(icon: "calendar", label: "Year", value: coin.year)
            DetailRow(icon: "circle.stack", label: "Metal", value: coin.metal)
            DetailRow(icon: "scalemass", label: "Weight", value: coin.weight)
            DetailRow(icon: "circle.dashed", label: "Diameter", value: coin.diameter)
            DetailRow(icon: "diamond", label: "Value", value: coin.value)
            Text(coin.about).textSelection(.enabled)
          } else {
            Text(chat.detail).textSelection(.enabled)
          }
        }
      }
    }
    .padding(28)
    .frame(minWidth: 600, minHeight: 400)
  }
}
