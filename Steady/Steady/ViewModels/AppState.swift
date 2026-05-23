import Combine
import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var showRescueFlow = false
    @Published var selectedTab: SteadyTab = .home
}

enum SteadyTab: Hashable {
    case home
    case rescue
    case journal
    case progress
    case settings
}
