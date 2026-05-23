import Foundation

enum BibleProvider: String, Codable, CaseIterable {
    case youVersion = "YouVersion"
    case apiBible = "API.Bible"
    case mock = "Mock"
}

struct BibleVersion: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    var abbreviation: String
    var language: String
    var provider: BibleProvider
    var isPreferredTagalogVersion: Bool
    var isAvailable: Bool
    var availabilityNote: String?

    init(
        id: String,
        name: String,
        abbreviation: String,
        language: String = "English",
        provider: BibleProvider,
        isPreferredTagalogVersion: Bool = false,
        isAvailable: Bool = true,
        availabilityNote: String? = nil
    ) {
        self.id = id
        self.name = name
        self.abbreviation = abbreviation
        self.language = language
        self.provider = provider
        self.isPreferredTagalogVersion = isPreferredTagalogVersion
        self.isAvailable = isAvailable
        self.availabilityNote = availabilityNote
    }
}

struct BibleBook: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    var abbreviation: String
    var testament: String
}

struct BibleChapter: Identifiable, Hashable, Codable {
    var id: String
    var bookId: String
    var number: Int
    var title: String
}

struct BibleVerse: Identifiable, Hashable, Codable {
    var id: String
    var bibleId: String
    var chapterId: String
    var reference: String
    var text: String
    var verseNumber: Int
    var translation: String
}

struct BibleChapterContent: Identifiable, Hashable, Codable {
    var id: String { chapterId }
    var bibleId: String
    var chapterId: String
    var reference: String
    var translation: String
    var verses: [BibleVerse]
}

struct SeekResponse: Identifiable, Hashable, Codable {
    var id = UUID()
    var query: String
    var verses: [BibleVerse]
    var reflectionText: String
    var encouragementText: String
    var suggestedPrayer: String
    var isSafetyResponse: Bool = false
}

struct SeekMessage: Identifiable, Hashable, Codable {
    enum Role: String, Codable {
        case user
        case assistant
    }

    var id = UUID()
    var role: Role
    var text: String
    var createdAt = Date()
}

