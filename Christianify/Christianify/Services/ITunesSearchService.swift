import Foundation

struct ITunesSearchResponse: Decodable {
    let results: [ITunesTrack]
}

struct ITunesTrack: Decodable {
    let trackId: Int?
    let trackName: String?
    let artistName: String?
    let artworkUrl100: String?
    let previewUrl: String?
    let trackTimeMillis: Int?
    let kind: String?
}

struct ITunesSearchService {
    func searchTracks(query: String) async throws -> [Track] {
        var components = URLComponents(string: "https://itunes.apple.com/search")
        components?.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "country", value: "US"),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "25"),
            URLQueryItem(name: "explicit", value: "No")
        ]

        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(ITunesSearchResponse.self, from: data)
        return decoded.results.compactMap { item in
            guard
                item.kind == "song",
                let id = item.trackId,
                let title = item.trackName,
                let artist = item.artistName,
                let previewURL = item.previewUrl,
                !previewURL.isEmpty
            else {
                return nil
            }

            let artwork = item.artworkUrl100?
                .replacingOccurrences(of: "100x100bb", with: "600x600bb")
                ?? ""

            return Track(
                id: "itunes-\(id)",
                title: title,
                artist: artist,
                artworkURL: artwork,
                audioURL: previewURL,
                duration: TimeInterval(item.trackTimeMillis ?? 30_000) / 1000,
                source: .iTunesPreview
            )
        }
    }
}
