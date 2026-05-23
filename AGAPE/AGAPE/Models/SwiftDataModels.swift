import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var createdAt: Date
    var isGuest: Bool
    var selectedTheme: String
    var preferredFont: String
    var hasCompletedOnboarding: Bool

    init(
        id: UUID = UUID(),
        displayName: String = "Beloved",
        createdAt: Date = Date(),
        isGuest: Bool = true,
        selectedTheme: String = "Midnight",
        preferredFont: String = "Serif",
        hasCompletedOnboarding: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.createdAt = createdAt
        self.isGuest = isGuest
        self.selectedTheme = selectedTheme
        self.preferredFont = preferredFont
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }
}

@Model
final class ReadingPreference {
    @Attribute(.unique) var id: UUID
    var fontSize: Double
    var lineSpacing: Double
    var useSerif: Bool
    var theme: String
    var immersiveModeEnabled: Bool
    var goldAccentEnabled: Bool

    init(
        id: UUID = UUID(),
        fontSize: Double = 20,
        lineSpacing: Double = 9,
        useSerif: Bool = true,
        theme: String = "Midnight",
        immersiveModeEnabled: Bool = false,
        goldAccentEnabled: Bool = true
    ) {
        self.id = id
        self.fontSize = fontSize
        self.lineSpacing = lineSpacing
        self.useSerif = useSerif
        self.theme = theme
        self.immersiveModeEnabled = immersiveModeEnabled
        self.goldAccentEnabled = goldAccentEnabled
    }
}

@Model
final class SavedVerse {
    @Attribute(.unique) var id: UUID
    var bibleId: String
    var bookId: String
    var chapterId: String
    var verseId: String
    var reference: String
    var text: String
    var translation: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        bibleId: String,
        bookId: String,
        chapterId: String,
        verseId: String,
        reference: String,
        text: String,
        translation: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.bibleId = bibleId
        self.bookId = bookId
        self.chapterId = chapterId
        self.verseId = verseId
        self.reference = reference
        self.text = text
        self.translation = translation
        self.createdAt = createdAt
    }
}

@Model
final class VerseHighlight {
    @Attribute(.unique) var id: UUID
    var verseId: String
    var reference: String
    var text: String
    var colorName: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        verseId: String,
        reference: String,
        text: String,
        colorName: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.verseId = verseId
        self.reference = reference
        self.text = text
        self.colorName = colorName
        self.createdAt = createdAt
    }
}

@Model
final class VerseNote {
    @Attribute(.unique) var id: UUID
    var verseId: String
    var reference: String
    var noteText: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        verseId: String,
        reference: String,
        noteText: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.verseId = verseId
        self.reference = reference
        self.noteText = noteText
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class ReflectionEntry {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var mood: String
    var tagsEncoded: String
    var attachedVerseReference: String?
    var attachedVerseText: String?
    var createdAt: Date
    var updatedAt: Date

    var tags: [String] {
        get { tagsEncoded.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
        set { tagsEncoded = newValue.joined(separator: ",") }
    }

    init(
        id: UUID = UUID(),
        title: String = "",
        content: String = "",
        mood: String = "peaceful",
        tags: [String] = [],
        attachedVerseReference: String? = nil,
        attachedVerseText: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.mood = mood
        self.tagsEncoded = tags.joined(separator: ",")
        self.attachedVerseReference = attachedVerseReference
        self.attachedVerseText = attachedVerseText
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class VerseCollection {
    @Attribute(.unique) var id: UUID
    var name: String
    var descriptionText: String
    var createdAt: Date
    var verseReferencesEncoded: String

    var verseReferences: [String] {
        get { verseReferencesEncoded.split(separator: "|").map(String.init) }
        set { verseReferencesEncoded = newValue.joined(separator: "|") }
    }

    init(
        id: UUID = UUID(),
        name: String,
        descriptionText: String = "",
        createdAt: Date = Date(),
        verseReferences: [String] = []
    ) {
        self.id = id
        self.name = name
        self.descriptionText = descriptionText
        self.createdAt = createdAt
        self.verseReferencesEncoded = verseReferences.joined(separator: "|")
    }
}

@Model
final class SeekQuery {
    @Attribute(.unique) var id: UUID
    var queryText: String
    var mood: String?
    var createdAt: Date

    init(id: UUID = UUID(), queryText: String, mood: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.queryText = queryText
        self.mood = mood
        self.createdAt = createdAt
    }
}

@Model
final class SeekResultRecord {
    @Attribute(.unique) var id: UUID
    var queryText: String
    var verseReference: String
    var verseText: String
    var reflectionText: String
    var encouragementText: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        queryText: String,
        verseReference: String,
        verseText: String,
        reflectionText: String,
        encouragementText: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.queryText = queryText
        self.verseReference = verseReference
        self.verseText = verseText
        self.reflectionText = reflectionText
        self.encouragementText = encouragementText
        self.createdAt = createdAt
    }
}

@Model
final class DownloadedBible {
    @Attribute(.unique) var id: UUID
    var bibleId: String
    var name: String
    var abbreviation: String
    var downloadedAt: Date?
    var isDownloaded: Bool
    var storageSizeText: String

    init(
        id: UUID = UUID(),
        bibleId: String,
        name: String,
        abbreviation: String,
        downloadedAt: Date? = nil,
        isDownloaded: Bool = false,
        storageSizeText: String = "Not downloaded"
    ) {
        self.id = id
        self.bibleId = bibleId
        self.name = name
        self.abbreviation = abbreviation
        self.downloadedAt = downloadedAt
        self.isDownloaded = isDownloaded
        self.storageSizeText = storageSizeText
    }
}

@Model
final class HandwrittenNote {
    @Attribute(.unique) var id: UUID
    var title: String
    var drawingDataPath: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "Untitled",
        drawingDataPath: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.drawingDataPath = drawingDataPath
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

