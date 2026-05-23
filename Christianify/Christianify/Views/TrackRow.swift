import SwiftUI

struct TrackRow: View {
    let track: Track

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: track.artworkURL)) { phase in
                switch phase {
                case .empty:
                    artworkPlaceholder
                        .overlay {
                            ProgressView()
                                .tint(.white.opacity(0.65))
                        }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    artworkPlaceholder
                @unknown default:
                    artworkPlaceholder
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(track.title)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(track.artist)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundStyle(SanctuaryTheme.textSecondary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(track.sourceBadge)
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .foregroundStyle(.white)
                        .background(track.source == .jamendo ? Color.green.opacity(0.22) : SanctuaryTheme.violet.opacity(0.28))
                        .clipShape(Capsule())

                    Text(track.sourceName)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(SanctuaryTheme.textMuted)
                }
            }

            Spacer(minLength: 10)

            Image(systemName: "play.circle.fill")
                .font(.title2)
                .foregroundStyle(SanctuaryTheme.gold)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    private var artworkPlaceholder: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [SanctuaryTheme.blue, SanctuaryTheme.violet],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                Image(systemName: "music.note")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.86))
            }
    }
}
