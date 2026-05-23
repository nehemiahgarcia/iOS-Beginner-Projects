import SwiftData
import SwiftUI

struct DownloadManagerView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @Query(sort: \DownloadedAsset.createdAt, order: .reverse) private var downloads: [DownloadedAsset]

    var body: some View {
        ZStack {
            SanctuaryBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    SanctuaryScreenHeader(title: "Streaming", subtitle: "MVP player")

                    VStack(alignment: .leading, spacing: 16) {
                        Label("Downloads are disabled", systemImage: "icloud.slash")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)

                        Text("Christianify now streams directly from remote .mp3 and .m4a URLs using AVPlayer. No caching or temporary audio files are required for this MVP.")
                            .font(.subheadline)
                            .foregroundStyle(SanctuaryTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let track = audioEnvironment.currentTrack {
                            Divider().overlay(Color.white.opacity(0.18))

                            TrackRowView(track: track, onPlay: { audioEnvironment.play(track: track) }, onMore: { })
                        }
                    }
                    .padding(18)
                    .glassCard(cornerRadius: 22)
                }
                .padding(20)
            }
        }
        .navigationTitle("Downloads")
        .sanctuaryInlineNavigationTitle()
    }
}
