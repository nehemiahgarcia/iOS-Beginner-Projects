import SwiftUI

struct AlbumArtView: View {
    let track: Track
    var size: CGFloat

    var body: some View {
        ZStack {
            if let artworkURL = URL(string: track.artworkURL), !track.artworkURL.isEmpty {
                AsyncImage(url: artworkURL) { phase in
                    switch phase {
                    case .empty:
                        placeholder
                            .overlay {
                                ProgressView()
                                    .tint(.white.opacity(0.72))
                            }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
        .shadow(color: SanctuaryTheme.blue.opacity(0.25), radius: size * 0.28)
        .accessibilityLabel("\(track.title) artwork")
    }

    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [SanctuaryTheme.blue, SanctuaryTheme.violet, SanctuaryTheme.gold],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Image(systemName: "music.note")
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundStyle(.white.opacity(0.88))
        }
    }
}

struct TrackRowView: View {
    let track: Track
    var showsIndex: Int?
    var onPlay: () -> Void
    var onMore: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            if let showsIndex {
                Text("\(showsIndex)")
                    .font(.system(.caption, design: .monospaced, weight: .semibold))
                    .foregroundStyle(SanctuaryTheme.textMuted)
                    .frame(width: 18)
            }

            Button(action: onPlay) {
                HStack(spacing: 12) {
                    AlbumArtView(track: track, size: 48)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(track.title)
                            .font(.system(.subheadline, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        Text(track.artist)
                            .font(.caption)
                            .foregroundStyle(SanctuaryTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer()

            if track.isDownloaded {
                Image(systemName: "icloud.and.arrow.down.fill")
                    .font(.caption)
                    .foregroundStyle(SanctuaryTheme.teal)
            }

            Button(action: onMore) {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .bold))
                    .frame(width: 34, height: 34)
                    .foregroundStyle(SanctuaryTheme.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
    }
}

struct PlaylistCardView: View {
    let playlist: Playlist

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [SanctuaryTheme.violet, SanctuaryTheme.blue, SanctuaryTheme.teal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(1, contentMode: .fit)

                Image(systemName: playlist.coverName)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(18)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(playlist.name)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(playlist.subtitle)
                    .font(.caption)
                    .foregroundStyle(SanctuaryTheme.textSecondary)
                    .lineLimit(2)
            }
        }
        .frame(width: 164)
    }
}

struct SanctuaryScreenHeader: View {
    let title: String
    var subtitle: String?
    var trailingSystemImage: String?
    var trailingAction: (() -> Void)?

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(SanctuaryTheme.textSecondary)
                        .textCase(.uppercase)
                }

                Text(title)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }

            Spacer()

            if let trailingSystemImage, let trailingAction {
                IconCircleButton(systemImage: trailingSystemImage, action: trailingAction)
            }
        }
    }
}
