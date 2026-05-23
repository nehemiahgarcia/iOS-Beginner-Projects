import SwiftUI

@main
struct TropaPetApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = PetViewModel()

    var body: some Scene {
        WindowGroup("Tropa Pet") {
            ContentView(viewModel: viewModel)
                #if os(macOS)
                .frame(minWidth: 430, minHeight: 760)
                #endif
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase != .active {
                        viewModel.saveAll()
                    }
                }
        }
        #if os(macOS)
        .defaultSize(width: 470, height: 820)
        .windowResizability(.contentMinSize)
        #endif
    }
}
