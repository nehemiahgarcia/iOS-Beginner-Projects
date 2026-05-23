import SwiftUI

struct PlaylistDetailView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @State private var selectedTrack: Track?

    let playlist: Playlist

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                header

                HStack(spacing: 12) {
                    Button {
                        if let firstTrack = MockSanctuaryData.tracks.first {
                            audioEnvironment.play(track: firstTrack)
                        }
                    } label: {
                        Label("Play", systemImage: "play.fill")
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .foregroundStyle(.black)
                            .background(SanctuaryTheme.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button {
                        if let randomTrack = MockSanctuaryData.tracks.randomElement() {
                            audioEnvironment.play(track: randomTrack)
                        }
                    } label: {
                        Label("Shuffle", systemImage: "shuffle")
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .foregroundStyle(.white)
                            .glassCard(cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }

                VStack(spacing: 8) {
                    ForEach(Array(MockSanctuaryData.tracks.enumerated()), id: \.element.id) { index, track in
                        TrackRowView(
                            track: track,
                            showsIndex: index + 1,
                            onPlay: { audioEnvironment.play(track: track) },
                            onMore: { selectedTrack = track }
                        )
                        .padding(.horizontal, 12)
                        .glassCard(cornerRadius: 16, strokeOpacity: 0.10)
                    }
                }
            }
            .padding(20)
        }
        .background(SanctuaryBackground())
        .navigationTitle(playlist.name)
        .sanctuaryInlineNavigationTitle()
        .sheet(item: $selectedTrack) { track in
            SongActionSheet(track: track)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(LinearGradient(colors: [SanctuaryTheme.violet, SanctuaryTheme.blue, SanctuaryTheme.gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 310)
                    .overlay {
                        Image(systemName: playlist.coverName)
                            .font(.system(size: 78, weight: .bold))
                            .foregroundStyle(.white.opacity(0.88))
                    }

                VStack(alignment: .leading, spacing: 8) {
                    Text(playlist.name)
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)

                    Text(playlist.subtitle)
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.72))
                }
                .padding(22)
            }
            .shadow(color: SanctuaryTheme.violet.opacity(0.28), radius: 28, x: 0, y: 16)
        }
    }
}
