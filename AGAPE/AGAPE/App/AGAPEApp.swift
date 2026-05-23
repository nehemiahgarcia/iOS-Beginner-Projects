import SwiftData
import SwiftUI

@main
struct AGAPEApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootFlowView()
                .environmentObject(appState)
                .modelContainer(Self.modelContainer)
                .preferredColorScheme(.dark)
        }
    }

    private static var modelContainer: ModelContainer = {
        let schema = Schema([
            UserProfile.self,
            ReadingPreference.self,
            SavedVerse.self,
            VerseHighlight.self,
            VerseNote.self,
            ReflectionEntry.self,
            VerseCollection.self,
            SeekQuery.self,
            SeekResultRecord.self,
            DownloadedBible.self,
            HandwrittenNote.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create AGAPE model container: \(error)")
        }
    }()
}

@MainActor
final class AppState: ObservableObject {
    @Published var showSplash = true
    @Published var hasCompletedOnboarding = false
    @Published var isGuest = true

    let bibleService: BibleContentService
    let seekService: SeekService

    init(
        bibleService: BibleContentService = BibleProviderRouter(),
        seekService: SeekService = MockSeekService()
    ) {
        self.bibleService = bibleService
        self.seekService = seekService
    }

    func finishSplash() async {
        try? await Task.sleep(for: .seconds(1.4))
        showSplash = false
    }

    func enterGuestMode() {
        isGuest = true
        hasCompletedOnboarding = true
    }
}

struct RootFlowView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Group {
            if appState.showSplash {
                SplashView()
                    .task { await appState.finishSplash() }
            } else if appState.hasCompletedOnboarding {
                MainTabView()
            } else {
                IntroFlowView()
            }
        }
        .animation(.easeInOut(duration: 0.5), value: appState.showSplash)
        .animation(.easeInOut(duration: 0.5), value: appState.hasCompletedOnboarding)
    }
}

