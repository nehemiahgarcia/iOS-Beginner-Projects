import Foundation

enum SanctuarySearchError: LocalizedError {
    case noWhitelistedResults

    var errorDescription: String? {
        switch self {
        case .noWhitelistedResults:
            "No whitelisted Christian worship results found."
        }
    }
}

struct SanctuarySearchService {
    func search(query: String) async throws -> [Track] {
        let localResults = MockSanctuaryData.filteredTracks(for: query)
        guard !localResults.isEmpty else { throw SanctuarySearchError.noWhitelistedResults }
        return localResults
    }
}
