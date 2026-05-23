import SwiftUI

struct ArtistProfileView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    let artistName: String

    private var tracks: [Track] {
        MockSanctuaryData.tracks.filter {
            $0.artist.localizedCaseInsensitiveContains(artistName)
            || $0.channelName.localizedCaseInsensitiveContains(artistName)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Circle()
                        .fill(LinearGradient(colors: [SanctuaryTheme.blue, SanctuaryTheme.teal, SanctuaryTheme.gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 150, height: 150)
                        .overlay {
                            Text(String(artistName.prefix(1)))
                                .font(.system(size: 58, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        .shadow(color: SanctuaryTheme.blue.opacity(0.34), radius: 30, x: 0, y: 18)

                    VStack(spacing: 8) {
                        Text(artistName)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Button("Follow") { }
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .foregroundStyle(.black)
                            .background(SanctuaryTheme.gold, in: Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 22)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Top Worship Hits")
                        .sectionTitleStyle()

                    ForEach(tracks.isEmpty ? MockSanctuaryData.tracks.prefix(4).map { $0 } : tracks) { track in
                        TrackRowView(track: track, onPlay: { audioEnvironment.play(track: track) }, onMore: { })
                            .padding(.horizontal, 12)
                            .glassCard(cornerRadius: 16, strokeOpacity: 0.10)
                    }
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("Albums")
                        .sectionTitleStyle()

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(MockSanctuaryData.playlists) { playlist in
                                PlaylistCardView(playlist: playlist)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(SanctuaryBackground())
        .navigationTitle(artistName)
        .sanctuaryInlineNavigationTitle()
    }
}
