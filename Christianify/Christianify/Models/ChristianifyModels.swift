import Foundation
import SwiftData

@Model
final class Playlist: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var subtitle: String
    var coverName: String
    var trackIDs: [UUID]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        subtitle: String = "",
        coverName: String = "sparkles",
        trackIDs: [UUID] = [],
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.coverName = coverName
        self.trackIDs = trackIDs
        self.createdAt = createdAt
    }
}

@Model
final class DownloadedAsset: Identifiable {
    @Attribute(.unique) var id: UUID
    var trackID: UUID
    var localFileName: String
    var progress: Double
    var isComplete: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        trackID: UUID,
        localFileName: String,
        progress: Double = 0,
        isComplete: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.trackID = trackID
        self.localFileName = localFileName
        self.progress = progress
        self.isComplete = isComplete
        self.createdAt = createdAt
    }
}

struct MoodCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let systemImage: String
}

enum ChristianChannel {
    static let whitelist = [
        "UC_ElevationWorship",
        "UC_HillsongWorship",
        "UC_MaverickCityMusic",
        "UC_VictoryWorship",
        "UC_CCFWorship"
    ]
}
