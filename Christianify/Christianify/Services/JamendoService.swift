import Foundation

struct JamendoResponse: Decodable {
    let results: [JamendoTrack]
}

struct JamendoTrack: Decodable {
    let id: String
    let name: String
    let artist_name: String
    let album_image: String?
    let image: String?
    let audio: String?
    let duration: Int?
}

struct JamendoService {
    private let clientID = "YOUR_JAMENDO_CLIENT_ID"

    var isConfigured: Bool {
        clientID != "YOUR_JAMENDO_CLIENT_ID" && !clientID.isEmpty
    }

    func searchTracks(query: String) async throws -> [Track] {
        guard isConfigured else {
            return []
        }

        var components = URLComponents(string: "https://api.jamendo.com/v3.0/tracks/")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "limit", value: "25"),
            URLQueryItem(name: "search", value: query),
            URLQueryItem(name: "include", value: "musicinfo"),
            URLQueryItem(name: "audioformat", value: "mp32"),
            URLQueryItem(name: "imagesize", value: "600"),
            URLQueryItem(name: "order", value: "popularity_total")
        ]

        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(JamendoResponse.self, from: data)
        return decoded.results.compactMap { item in
            guard let audioURL = item.audio, !audioURL.isEmpty else {
                return nil
            }

            return Track(
                id: "jamendo-\(item.id)",
                title: item.name,
                artist: item.artist_name,
                artworkURL: item.album_image ?? item.image ?? "",
                audioURL: audioURL,
                duration: TimeInterval(item.duration ?? 0),
                source: .jamendo
            )
        }
    }
}
