import Foundation

struct Track: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let artist: String
    let artworkURL: String
    let audioURL: String
    let duration: TimeInterval
    let source: TrackSource

    init(
        id: String = UUID().uuidString,
        title: String,
        artist: String,
        artworkURL: String = "",
        audioURL: String = "",
        duration: TimeInterval = 0,
        source: TrackSource = .iTunesPreview
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.artworkURL = artworkURL
        self.audioURL = audioURL
        self.duration = duration
        self.source = source
    }

    init(
        id: UUID = UUID(),
        title: String,
        artist: String,
        channelName: String,
        channelID: String,
        artworkURL: String = "",
        audioURL: String = "",
        duration: TimeInterval = 0,
        isDownloaded: Bool = false,
        createdAt: Date = .now
    ) {
        self.init(
            id: id.uuidString,
            title: title,
            artist: artist,
            artworkURL: artworkURL,
            audioURL: audioURL,
            duration: duration,
            source: channelID == "jamendo" ? .jamendo : .iTunesPreview
        )
    }
}

enum TrackSource: String, Codable {
    case iTunesPreview
    case jamendo
}

extension Track {
    var sourceBadge: String {
        switch source {
        case .iTunesPreview:
            return "30-sec Preview"
        case .jamendo:
            return "Full Track"
        }
    }

    var sourceName: String {
        switch source {
        case .iTunesPreview:
            return "iTunes"
        case .jamendo:
            return "Jamendo"
        }
    }

    var channelName: String {
        sourceName
    }

    var channelID: String {
        switch source {
        case .iTunesPreview:
            return "itunes-preview"
        case .jamendo:
            return "jamendo"
        }
    }

    var isDownloaded: Bool {
        false
    }
}
