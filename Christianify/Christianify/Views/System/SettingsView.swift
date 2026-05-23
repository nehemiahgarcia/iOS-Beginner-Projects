import SwiftData
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @Environment(\.modelContext) private var modelContext
    @Query private var downloads: [DownloadedAsset]

    @AppStorage("prefersLightMode") private var prefersLightMode = false
    @AppStorage("highResStreaming") private var highResStreaming = true
    @State private var playbackReset = false

    var body: some View {
        NavigationStack {
            ZStack {
                SanctuaryBackground()

                List {
                    Section {
                        Toggle(isOn: $prefersLightMode) {
                            Label("Light Mode", systemImage: "sun.max")
                        }

                        Toggle(isOn: $highResStreaming) {
                            Label("High-Res Stream", systemImage: "waveform")
                        }
                    }

                    Section {
                        NavigationLink {
                            DownloadManagerView()
                        } label: {
                            Label("Download Manager", systemImage: "arrow.down.circle")
                        }

                        NavigationLink {
                            QueueView()
                        } label: {
                            Label("Queue", systemImage: "list.bullet")
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            resetPlayback()
                        } label: {
                            Label(playbackReset ? "Playback Reset" : "Reset Playback", systemImage: "stop.circle")
                        }
                    }

                    Section {
                        Text("Christianify v1.0 • Crafted by Nehemiah")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(SanctuaryTheme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .listRowBackground(Color.clear)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .sanctuaryInlineNavigationTitle()
        }
    }

    private func resetPlayback() {
        audioEnvironment.resetPlayback()

        for download in downloads {
            modelContext.delete(download)
        }

        try? modelContext.save()
        playbackReset = true
    }
}
