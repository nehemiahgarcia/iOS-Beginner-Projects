//
//  ChristianifyApp.swift
//  Christianify
//
//  Created by Nehemiah on 5/11/26.
//

import SwiftUI
import SwiftData

@main
struct ChristianifyApp: App {
    @StateObject private var audioEnvironment = PlayerViewModel()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Playlist.self,
            DownloadedAsset.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioEnvironment)
        }
        .modelContainer(sharedModelContainer)
    }
}
