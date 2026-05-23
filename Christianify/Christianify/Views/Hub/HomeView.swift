import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedTrack: Track?

    let openSettings: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    SanctuaryScreenHeader(
                        title: viewModel.greeting,
                        subtitle: "Christianify",
                        trailingSystemImage: "gearshape",
                        trailingAction: openSettings
                    )

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Daily Flow")
                            .sectionTitleStyle()

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(viewModel.devotionalPlaylists) { playlist in
                                    NavigationLink {
                                        PlaylistDetailView(playlist: playlist)
                                    } label: {
                                        PlaylistCardView(playlist: playlist)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("New Releases")
                                .sectionTitleStyle()

                            Spacer()

                            NavigationLink {
                                ArtistProfileView(artistName: "Elevation Worship")
                            } label: {
                                Label("Artists", systemImage: "person.crop.circle")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(SanctuaryTheme.gold)
                            }
                        }

                        VStack(spacing: 8) {
                            ForEach(Array(viewModel.newReleases.enumerated()), id: \.element.id) { index, track in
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
                }
                .padding(.horizontal, 20)
                .padding(.top, 22)
            }
            .background(SanctuaryBackground())
            .sanctuaryNavigationBarHidden(true)
            .onAppear(perform: viewModel.refreshCuratedFeed)
            .sheet(item: $selectedTrack) { track in
                SongActionSheet(track: track)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
    }
}
