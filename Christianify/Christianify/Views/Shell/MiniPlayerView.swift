import SwiftUI

struct MiniPlayerView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    let onExpand: () -> Void

    var body: some View {
        if let track = audioEnvironment.currentTrack {
            Button(action: onExpand) {
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        AlbumArtView(track: track, size: 46)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(track.title)
                                .font(.system(.subheadline, design: .rounded, weight: .bold))
                                .lineLimit(1)
                                .foregroundStyle(.white)

                            HStack(spacing: 6) {
                                Text(track.artist)
                                    .font(.caption)
                                    .lineLimit(1)
                                    .foregroundStyle(SanctuaryTheme.textSecondary)

                                Text(track.source == .iTunesPreview ? "Preview" : "Full Track")
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .foregroundStyle(.white)
                                    .background(track.source == .jamendo ? Color.green.opacity(0.22) : SanctuaryTheme.violet.opacity(0.28))
                                    .clipShape(Capsule())
                            }
                        }

                        Spacer()

                        Button {
                            audioEnvironment.togglePlayback()
                        } label: {
                            Image(systemName: audioEnvironment.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 16, weight: .bold))
                                .frame(width: 38, height: 38)
                                .foregroundStyle(.black)
                                .background(SanctuaryTheme.gold, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.white.opacity(0.12))

                            Rectangle()
                                .fill(SanctuaryTheme.gold)
                                .frame(width: proxy.size.width * audioEnvironment.progress)
                        }
                    }
                    .frame(height: 1)
                }
                .glassCard(cornerRadius: 12)
            }
            .buttonStyle(.plain)
        }
    }
}
