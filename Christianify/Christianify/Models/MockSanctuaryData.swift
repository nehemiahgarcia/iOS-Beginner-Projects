import Foundation

enum MockSanctuaryData {
    static let tracks: [Track] = [
        Track(title: "What A Beautiful Name", artist: "Hillsong Worship", duration: 342, source: .iTunesPreview),
        Track(title: "Way Maker", artist: "Leeland", duration: 504, source: .iTunesPreview),
        Track(title: "See A Victory", artist: "Elevation Worship", duration: 364, source: .iTunesPreview),
        Track(title: "Pag-Ibig Na Kay Ganda", artist: "Victory Worship", duration: 322, source: .iTunesPreview),
        Track(title: "Love Of God", artist: "Brandon Lake & Phil Wickham", duration: 325, source: .iTunesPreview),
        Track(title: "Graves Into Gardens", artist: "Elevation Worship", duration: 565, source: .iTunesPreview),
        Track(title: "Goodness of God", artist: "Bethel Music", duration: 304, source: .iTunesPreview),
        Track(title: "Promises", artist: "Maverick City Music", duration: 647, source: .iTunesPreview)
    ]

    static let playlists: [Playlist] = [
        Playlist(name: "Daily Devotional", subtitle: "Soft worship for morning prayer", coverName: "sunrise.fill"),
        Playlist(name: "Tagalog Worship", subtitle: "Local church favorites", coverName: "music.mic"),
        Playlist(name: "Deep Focus Prayer", subtitle: "Instrumental and reflective", coverName: "moon.stars.fill"),
        Playlist(name: "Praise Break", subtitle: "Bright songs for joyful worship", coverName: "sparkles")
    ]

    static let moods: [MoodCategory] = [
        MoodCategory(title: "Praise", subtitle: "Joyful anthems", systemImage: "hands.clap.fill"),
        MoodCategory(title: "Worship", subtitle: "Deep reflection", systemImage: "heart.fill"),
        MoodCategory(title: "Tagalog", subtitle: "Local favorites", systemImage: "music.mic"),
        MoodCategory(title: "Instrumental", subtitle: "Prayer focus", systemImage: "pianokeys")
    ]

    static func filteredTracks(for query: String) -> [Track] {
        let cleanQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanQuery.isEmpty else {
            return tracks
        }

        return tracks.filter {
            $0.title.localizedCaseInsensitiveContains(cleanQuery)
            || $0.artist.localizedCaseInsensitiveContains(cleanQuery)
            || $0.channelName.localizedCaseInsensitiveContains(cleanQuery)
        }
    }
}
