import SwiftUI

struct DeepAudioView: View {
    @EnvironmentObject private var player: PlayerViewModel

    var body: some View {
        ZStack {
            SanctuaryBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    SanctuaryScreenHeader(title: "Source Console", subtitle: sourceName)

                    VStack(alignment: .leading, spacing: 18) {
                        Label(sourceName, systemImage: "bolt.fill")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)

                        Text(sourceDescription)
                            .font(.subheadline)
                            .foregroundStyle(SanctuaryTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let track = player.currentTrack {
                            Divider().overlay(Color.white.opacity(0.18))

                            VStack(alignment: .leading, spacing: 8) {
                                Text(track.title)
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(.white)

                                Text(track.audioURL.isEmpty ? "Missing audio URL" : track.audioURL)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundStyle(SanctuaryTheme.textMuted)
                                    .lineLimit(4)
                            }
                        }
                    }
                    .padding(18)
                    .glassCard(cornerRadius: 22)
                }
                .padding(20)
            }
        }
    }

    private var sourceName: String {
        player.currentTrack?.sourceName ?? "AVPlayer"
    }

    private var sourceDescription: String {
        switch player.currentTrack?.source {
        case .iTunesPreview:
            return "This is a labeled 30-second iTunes preview streamed through AVPlayer."
        case .jamendo:
            return "This is a free full Jamendo track streamed through AVPlayer."
        case nil:
            return "Search for a track, then tap a result to stream it through AVPlayer."
        }
    }
}
