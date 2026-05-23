import SwiftData
import SwiftUI

enum LibrarySegment: String, CaseIterable, Identifiable {
    case playlists = "Playlists"
    case artists = "Artists"
    case downloads = "Downloads"

    var id: String { rawValue }
}

struct LibraryView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @Query(sort: \Playlist.createdAt, order: .reverse) private var storedPlaylists: [Playlist]
    @Query(sort: \DownloadedAsset.createdAt, order: .reverse) private var downloads: [DownloadedAsset]

    @State private var selectedSegment: LibrarySegment = .playlists
    @State private var showingCreatePlaylist = false

    let openSettings: () -> Void

    private var playlists: [Playlist] {
        storedPlaylists.isEmpty ? MockSanctuaryData.playlists : storedPlaylists
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    SanctuaryScreenHeader(
                        title: "Library",
                        subtitle: "Offline vault",
                        trailingSystemImage: "gearshape",
                        trailingAction: openSettings
                    )

                    Picker("Library", selection: $selectedSegment) {
                        ForEach(LibrarySegment.allCases) { segment in
                            Text(segment.rawValue).tag(segment)
                        }
                    }
                    .pickerStyle(.segmented)

                    switch selectedSegment {
                    case .playlists:
                        playlistsView
                    case .artists:
                        artistsView
                    case .downloads:
                        downloadsView
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 22)
            }
            .background(SanctuaryBackground())
            .sanctuaryNavigationBarHidden(true)
            .sheet(isPresented: $showingCreatePlaylist) {
                CreatePlaylistModal()
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var playlistsView: some View {
        VStack(spacing: 12) {
            Button {
                showingCreatePlaylist = true
            } label: {
                Label("New Playlist", systemImage: "plus")
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(.black)
                    .background(SanctuaryTheme.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)

            ForEach(playlists) { playlist in
                NavigationLink {
                    PlaylistDetailView(playlist: playlist)
                } label: {
                    LibraryPlaylistRow(playlist: playlist)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var artistsView: some View {
        VStack(spacing: 12) {
            ForEach(["Elevation Worship", "Hillsong Worship", "Maverick City Music", "Victory Worship"], id: \.self) { artist in
                NavigationLink {
                    ArtistProfileView(artistName: artist)
                } label: {
                    HStack(spacing: 14) {
                        Circle()
                            .fill(LinearGradient(colors: [SanctuaryTheme.blue, SanctuaryTheme.gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 54, height: 54)
                            .overlay {
                                Text(String(artist.prefix(1)))
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                            }

                        Text(artist)
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundStyle(SanctuaryTheme.textMuted)
                    }
                    .padding(12)
                    .glassCard(cornerRadius: 18, strokeOpacity: 0.12)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var downloadsView: some View {
        VStack(spacing: 12) {
            NavigationLink {
                DownloadManagerView()
            } label: {
                Label("Download Manager", systemImage: "arrow.down.circle.fill")
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .foregroundStyle(.white)
                    .glassCard(cornerRadius: 18)
            }
            .buttonStyle(.plain)

            if downloads.isEmpty {
                EmptyStatesView(
                    title: "Streaming mode is active.",
                    message: "Downloads and temporary files are disabled for the MVP.",
                    systemImage: "antenna.radiowaves.left.and.right",
                    buttonTitle: "Browse Playlists"
                ) { selectedSegment = .playlists }
            } else {
                ForEach(MockSanctuaryData.tracks.filter(\.isDownloaded)) { track in
                    TrackRowView(track: track, onPlay: { audioEnvironment.play(track: track) }, onMore: { })
                        .padding(.horizontal, 12)
                        .glassCard(cornerRadius: 16, strokeOpacity: 0.10)
                }
            }
        }
    }
}

private struct LibraryPlaylistRow: View {
    let playlist: Playlist

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: [SanctuaryTheme.violet, SanctuaryTheme.teal], startPoint: .topLeading, endPoint: .bottomTrailing))

                Image(systemName: playlist.coverName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 4) {
                Text(playlist.name)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)

                Text(playlist.subtitle.isEmpty ? "Saved playlist" : playlist.subtitle)
                    .font(.caption)
                    .foregroundStyle(SanctuaryTheme.textSecondary)
            }

            Spacer()

            Image(systemName: "icloud.and.arrow.down.fill")
                .font(.caption)
                .foregroundStyle(SanctuaryTheme.teal)
        }
        .padding(12)
        .glassCard(cornerRadius: 18, strokeOpacity: 0.12)
    }
}
