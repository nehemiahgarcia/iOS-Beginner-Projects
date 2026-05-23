import Combine
import Foundation

final class HomeViewModel: ObservableObject {
    @Published var devotionalPlaylists = MockSanctuaryData.playlists
    @Published var newReleases = MockSanctuaryData.tracks

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        default:
            return "Good Evening"
        }
    }

    func refreshCuratedFeed() {
        newReleases = MockSanctuaryData.tracks
    }
}
