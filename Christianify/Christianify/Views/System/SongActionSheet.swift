import SwiftUI

struct SongActionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @State private var showingAddToPlaylist = false

    let track: Track

    var body: some View {
        ZStack {
            SanctuaryBackground()

            VStack(spacing: 18) {
                HStack(spacing: 14) {
                    AlbumArtView(track: track, size: 64)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(track.title)
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        Text(track.artist)
                            .font(.subheadline)
                            .foregroundStyle(SanctuaryTheme.textSecondary)
                    }

                    Spacer()
                }
                .padding(14)
                .glassCard(cornerRadius: 20)

                VStack(spacing: 10) {
                    actionRow(title: "Play Next", systemImage: "text.line.first.and.arrowtriangle.forward") {
                        audioEnvironment.queue.insert(track, at: 0)
                        dismiss()
                    }

                    actionRow(title: "Add to Queue", systemImage: "text.badge.plus") {
                        audioEnvironment.addToQueue(track)
                        dismiss()
                    }

                    actionRow(title: "Add to Playlist", systemImage: "plus.square.on.square") {
                        showingAddToPlaylist = true
                    }

                    actionRow(title: "Go to Artist", systemImage: "person.crop.circle") {
                        dismiss()
                    }

                    actionRow(title: "Remove Download", systemImage: "trash") {
                        dismiss()
                    }
                    .foregroundStyle(SanctuaryTheme.coral)
                }

                Spacer()
            }
            .padding(20)
        }
        .sheet(isPresented: $showingAddToPlaylist) {
            AddToPlaylistSheet(track: track)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private func actionRow(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 28)

                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .semibold))

                Spacer()
            }
            .foregroundStyle(.white)
            .padding(15)
            .glassCard(cornerRadius: 16, strokeOpacity: 0.10)
        }
        .buttonStyle(.plain)
    }
}
