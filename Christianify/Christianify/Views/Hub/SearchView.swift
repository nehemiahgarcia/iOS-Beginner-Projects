import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var player: PlayerViewModel
    @StateObject private var viewModel = SearchViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    if viewModel.isLoading {
                        loadingView
                    }

                    if !viewModel.isJamendoConfigured {
                        jamendoSetupNote
                    }

                    if !viewModel.knownTracks.isEmpty {
                        TrackSection(
                            title: "Known Songs",
                            subtitle: "30-second previews from iTunes",
                            tracks: viewModel.knownTracks,
                            onPlay: player.play(track:)
                        )
                    }

                    if !viewModel.fullTracks.isEmpty {
                        TrackSection(
                            title: "Free Full Tracks",
                            subtitle: "Playable full tracks from Jamendo",
                            tracks: viewModel.fullTracks,
                            onPlay: player.play(track:)
                        )
                    }

                    if let errorMessage = viewModel.errorMessage,
                       viewModel.knownTracks.isEmpty,
                       viewModel.fullTracks.isEmpty,
                       !viewModel.isLoading {
                        EmptyStatesView(
                            title: "No tracks found.",
                            message: errorMessage,
                            systemImage: "music.note.list",
                            buttonTitle: "Search Worship",
                            action: {
                                viewModel.searchText = "christian worship"
                                Task { await viewModel.search("christian worship") }
                            }
                        )
                        .padding(.top, 32)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 126)
            }
            .background(SanctuaryBackground())
            .navigationTitle("Search")
            .searchable(
                text: $viewModel.searchText,
                prompt: "Search Sanctuary..."
            )
        }
    }

    private var loadingView: some View {
        HStack(spacing: 10) {
            ProgressView()
                .tint(SanctuaryTheme.gold)

            Text("Searching iTunes and Jamendo...")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SanctuaryTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassCard(cornerRadius: 18)
    }

    private var jamendoSetupNote: some View {
        Label("Add a Jamendo client ID to enable full tracks. iTunes previews still work now.", systemImage: "info.circle")
            .font(.caption.weight(.semibold))
            .foregroundStyle(SanctuaryTheme.textSecondary)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 16, strokeOpacity: 0.08)
    }
}

private struct TrackSection: View {
    let title: String
    let subtitle: String
    let tracks: [Track]
    let onPlay: (Track) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .sectionTitleStyle()

                Text(subtitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(SanctuaryTheme.textSecondary)
            }

            VStack(spacing: 8) {
                ForEach(tracks) { track in
                    Button {
                        onPlay(track)
                    } label: {
                        TrackRow(track: track)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)
                    .glassCard(cornerRadius: 16, strokeOpacity: 0.10)
                }
            }
        }
    }
}

#Preview {
    SearchView()
        .environmentObject(PlayerViewModel())
}
