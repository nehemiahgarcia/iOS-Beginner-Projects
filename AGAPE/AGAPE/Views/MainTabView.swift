import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                ReadHomeView()
            }
            .tabItem { Label("Read", systemImage: "book") }

            NavigationStack {
                SeekHomeView()
            }
            .tabItem { Label("Seek", systemImage: "magnifyingglass") }

            NavigationStack {
                ReflectionHubView()
            }
            .tabItem { Label("Reflect", systemImage: "square.and.pencil") }

            NavigationStack {
                SavedVersesView()
            }
            .tabItem { Label("Library", systemImage: "bookmark") }

            NavigationStack {
                ProfileHomeView()
            }
            .tabItem { Label("Profile", systemImage: "person") }
        }
        .tint(AgapeColor.mutedGold)
    }
}

