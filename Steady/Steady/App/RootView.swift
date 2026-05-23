import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \UserProfile.createdAt) private var profiles: [UserProfile]
    @StateObject private var privacyService = PrivacyService()

    var body: some View {
        Group {
            if let profile = profiles.first {
                if !profile.hasCompletedOnboarding {
                    OnboardingFlowView(profile: profile)
                } else if profile.faceIDEnabled && !privacyService.isUnlocked {
                    PrivacyLockView(privacyService: privacyService)
                } else {
                    MainTabView()
                }
            } else {
                SwiftUI.ProgressView()
                    .tint(SteadyTheme.primaryAccent)
                    .steadyScreenBackground()
            }
        }
        .task {
            ensureProfileExists()
        }
    }

    private func ensureProfileExists() {
        guard profiles.isEmpty else { return }
        modelContext.insert(UserProfile())
        try? modelContext.save()
    }
}

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(SteadyTab.home)

            RescueHomeView()
                .tabItem {
                    Label("Rescue", systemImage: "shield.fill")
                }
                .tag(SteadyTab.rescue)

            JournalView()
                .tabItem {
                    Label("Journal", systemImage: "book.closed.fill")
                }
                .tag(SteadyTab.journal)

            SteadyProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(SteadyTab.progress)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(SteadyTab.settings)
        }
        .tint(SteadyTheme.primaryAccent)
        .preferredColorScheme(SteadyTheme.palette.preferredScheme)
        .fullScreenCover(isPresented: $appState.showRescueFlow) {
            RescueFlowView()
        }
    }
}
