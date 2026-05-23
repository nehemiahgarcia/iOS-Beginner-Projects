import Combine
import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var knownTracks: [Track] = []
    @Published private(set) var fullTracks: [Track] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    var isJamendoConfigured: Bool {
        jamendoService.isConfigured
    }

    private let iTunesService = ITunesSearchService()
    private let jamendoService = JamendoService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        Task {
            await search("christian worship")
        }

        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                Task { @MainActor [weak self] in
                    await self?.search(query)
                }
            }
            .store(in: &cancellables)
    }

    func search(_ query: String) async {
        let cleanQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalQuery = cleanQuery.isEmpty ? "christian worship" : cleanQuery

        isLoading = true
        errorMessage = nil

        async let iTunesTask: [Track] = {
            do {
                return try await iTunesService.searchTracks(query: finalQuery)
            } catch {
                return []
            }
        }()

        async let jamendoTask: [Track] = {
            do {
                return try await jamendoService.searchTracks(query: finalQuery)
            } catch {
                return []
            }
        }()

        let iTunesResults = await iTunesTask
        var jamendoResults = await jamendoTask

        if jamendoResults.isEmpty && !cleanQuery.isEmpty {
            let fallbacks = ["christian worship", "gospel", "spiritual", "prayer", "acoustic"]
            for fallback in fallbacks {
                do {
                    jamendoResults = try await jamendoService.searchTracks(query: fallback)
                    if !jamendoResults.isEmpty {
                        break
                    }
                } catch {
                    continue
                }
            }
        }

        knownTracks = iTunesResults
        fullTracks = jamendoResults

        if knownTracks.isEmpty && fullTracks.isEmpty {
            errorMessage = "No tracks found. Try worship, gospel, prayer, Hillsong, Elevation, Maverick City, Way Maker, or acoustic."
        }

        isLoading = false
    }
}
