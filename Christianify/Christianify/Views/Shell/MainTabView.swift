import SwiftUI

enum SanctuaryTab: String, CaseIterable, Identifiable {
    case home
    case search
    case library

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .search: "Search"
        case .library: "Library"
        }
    }

    var icon: String {
        switch self {
        case .home: "house"
        case .search: "magnifyingglass"
        case .library: "books.vertical"
        }
    }

    var activeIcon: String {
        switch self {
        case .home: "house.fill"
        case .search: "magnifyingglass"
        case .library: "books.vertical.fill"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @State private var selectedTab: SanctuaryTab = .search
    @State private var showingNowPlaying = false
    @State private var showingSettings = false

    var body: some View {
        ZStack(alignment: .bottom) {
            SanctuaryBackground()

            Group {
                switch selectedTab {
                case .home:
                    HomeView(openSettings: { showingSettings = true })
                case .search:
                    SearchView()
                case .library:
                    LibraryView(openSettings: { showingSettings = true })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, audioEnvironment.currentTrack == nil ? 88 : 158)

            VStack(spacing: 8) {
                if audioEnvironment.currentTrack != nil {
                    MiniPlayerView(onExpand: { showingNowPlaying = true })
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.horizontal, 16)
                }

                CustomTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, 14)
            }
            .padding(.bottom, 10)
            .animation(.spring(response: 0.35, dampingFraction: 0.82), value: audioEnvironment.currentTrack?.id)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sanctuaryPlayerPresentation(isPresented: $showingNowPlaying) {
            NowPlayingView()
        }
        .onChange(of: audioEnvironment.playerPresentationSignal) { _, _ in
            showingNowPlaying = audioEnvironment.currentTrack != nil
        }
    }
}

private struct CustomTabBar: View {
    @Binding var selectedTab: SanctuaryTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SanctuaryTab.allCases) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: selectedTab == tab ? tab.activeIcon : tab.icon)
                            .font(.system(size: 20, weight: .semibold))
                            .symbolEffect(.bounce, value: selectedTab == tab)
                            .foregroundStyle(selectedTab == tab ? SanctuaryTheme.gold : SanctuaryTheme.textSecondary)
                            .shadow(color: selectedTab == tab ? SanctuaryTheme.gold.opacity(0.7) : .clear, radius: 10)

                        Circle()
                            .fill(selectedTab == tab ? SanctuaryTheme.gold : .clear)
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
            }
        }
        .glassCard(cornerRadius: 24)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(height: 0.5)
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(PlayerViewModel())
}
