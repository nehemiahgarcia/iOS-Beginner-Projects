import SwiftUI

struct QueueView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                SanctuaryBackground()

                VStack(alignment: .leading, spacing: 16) {
                    SanctuaryScreenHeader(title: "Up Next", subtitle: "Queue")

                    List {
                        ForEach(audioEnvironment.queue) { track in
                            HStack(spacing: 12) {
                                Image(systemName: "line.3.horizontal")
                                    .foregroundStyle(SanctuaryTheme.textMuted)

                                AlbumArtView(track: track, size: 44)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(track.title)
                                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                                        .foregroundStyle(.white)

                                    Text(track.artist)
                                        .font(.caption)
                                        .foregroundStyle(SanctuaryTheme.textSecondary)
                                }
                            }
                            .listRowBackground(Color.clear)
                        }
                        .onMove(perform: audioEnvironment.moveQueueItem)
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .toolbar {
                #if os(iOS) || os(visionOS)
                EditButton()
                #endif
            }
        }
    }
}
