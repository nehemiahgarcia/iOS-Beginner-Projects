import SwiftUI

struct AddToPlaylistSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showingCreatePlaylist = false
    let track: Track

    var body: some View {
        NavigationStack {
            ZStack {
                SanctuaryBackground()

                VStack(spacing: 14) {
                    ForEach(MockSanctuaryData.playlists) { playlist in
                        Button {
                            dismiss()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(LinearGradient(colors: [SanctuaryTheme.blue, SanctuaryTheme.violet], startPoint: .topLeading, endPoint: .bottomTrailing))

                                    Image(systemName: playlist.coverName)
                                        .foregroundStyle(.white)
                                }
                                .frame(width: 48, height: 48)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(playlist.name)
                                        .font(.system(.headline, design: .rounded, weight: .bold))
                                        .foregroundStyle(.white)

                                    Text("Add \(track.title)")
                                        .font(.caption)
                                        .foregroundStyle(SanctuaryTheme.textSecondary)
                                }

                                Spacer()

                                Image(systemName: "plus")
                                    .font(.headline.bold())
                                    .foregroundStyle(SanctuaryTheme.gold)
                            }
                            .padding(12)
                            .glassCard(cornerRadius: 18)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()

                    PrimarySanctuaryButton(title: "New Playlist", systemImage: "plus") {
                        showingCreatePlaylist = true
                    }
                }
                .padding(20)
            }
            .navigationTitle("Add to Playlist")
            .sanctuaryInlineNavigationTitle()
            .sheet(isPresented: $showingCreatePlaylist) {
                CreatePlaylistModal()
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
    }
}
