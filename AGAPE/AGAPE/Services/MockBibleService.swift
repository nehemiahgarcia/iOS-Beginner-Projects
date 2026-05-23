import Foundation

final class MockBibleService: BibleContentService {
    private let mockBibleId = "mock-agape"

    func fetchAvailableBibles() async throws -> [BibleVersion] {
        [
            BibleVersion(
                id: mockBibleId,
                name: "AGAPE Mock Translation",
                abbreviation: "AGAPE",
                language: "English",
                provider: .mock,
                availabilityNote: "Mock public-domain-style placeholder text"
            ),
            BibleVersion(
                id: "asnd-unavailable",
                name: "ASND / Ang Salita ng Diyos",
                abbreviation: "ASND",
                language: "Tagalog",
                provider: .mock,
                isPreferredTagalogVersion: true,
                isAvailable: false,
                availabilityNote: "Unavailable in API. Open in YouVersion."
            )
        ]
    }

    func fetchBooks(bibleId: String) async throws -> [BibleBook] {
        [
            BibleBook(id: "GEN", name: "Genesis", abbreviation: "Gen", testament: "Old Testament"),
            BibleBook(id: "PSA", name: "Psalms", abbreviation: "Ps", testament: "Old Testament"),
            BibleBook(id: "PRO", name: "Proverbs", abbreviation: "Pr", testament: "Old Testament"),
            BibleBook(id: "MAT", name: "Matthew", abbreviation: "Mt", testament: "New Testament"),
            BibleBook(id: "JHN", name: "John", abbreviation: "Jn", testament: "New Testament"),
            BibleBook(id: "ROM", name: "Romans", abbreviation: "Ro", testament: "New Testament"),
            BibleBook(id: "PHP", name: "Philippians", abbreviation: "Php", testament: "New Testament")
        ]
    }

    func fetchChapters(bibleId: String, bookId: String) async throws -> [BibleChapter] {
        let count: Int
        switch bookId {
        case "PSA": count = 24
        case "JHN": count = 21
        case "MAT": count = 28
        case "ROM": count = 16
        default: count = 12
        }

        return (1...count).map {
            BibleChapter(id: "\(bookId).\($0)", bookId: bookId, number: $0, title: "\(bookName(for: bookId)) \($0)")
        }
    }

    func fetchChapterContent(bibleId: String, chapterId: String) async throws -> BibleChapterContent {
        let verses = mockVerses(for: chapterId)
        return BibleChapterContent(
            bibleId: mockBibleId,
            chapterId: chapterId,
            reference: chapterReference(for: chapterId),
            translation: "AGAPE",
            verses: verses
        )
    }

    func searchVerses(bibleId: String, query: String) async throws -> [BibleVerse] {
        let normalized = query.lowercased()
        let all = mockVerses(for: "JHN.3") + mockVerses(for: "PSA.23") + mockVerses(for: "PHP.4")
        let matches = all.filter {
            $0.reference.lowercased().contains(normalized) || $0.text.lowercased().contains(normalized)
        }
        return matches.isEmpty ? Array(all.prefix(3)) : matches
    }

    func fetchVerse(bibleId: String, verseId: String) async throws -> BibleVerse {
        let chapterId = verseId.split(separator: ".").dropLast().joined(separator: ".")
        return mockVerses(for: chapterId.isEmpty ? "JHN.3" : chapterId)
            .first { $0.id == verseId } ??
            mockVerses(for: "JHN.3")[0]
    }

    private func mockVerses(for chapterId: String) -> [BibleVerse] {
        let reference = chapterReference(for: chapterId)
        let lines: [String]
        switch chapterId {
        case "PSA.23":
            lines = [
                "The Shepherd watches over me; I am not left wanting.",
                "He leads me into quiet places where my soul can breathe.",
                "Even when the road grows dim, I do not walk abandoned.",
                "Mercy keeps company with me, and peace waits at the table."
            ]
        case "PHP.4":
            lines = [
                "Bring every anxious thought into prayer with a thankful heart.",
                "The peace of God can stand guard where fear has been loud.",
                "Let your mind rest on what is true, honorable, and gentle.",
                "Grace is enough for this moment, and strength is given one step at a time."
            ]
        case "MAT.11":
            lines = [
                "Come close when you are weary, and receive rest for your soul.",
                "The way of Christ is not crushing; it teaches the heart to breathe.",
                "Lay down the weight you were never meant to carry alone."
            ]
        case "ISA.41":
            lines = [
                "Do not be afraid; you are held by a faithful hand.",
                "Strength will meet you where your courage feels small."
            ]
        default:
            lines = [
                "God loved the world with a love beyond measure, giving hope instead of distance.",
                "Light came near, not to condemn the weary, but to invite them home.",
                "The one who trusts this light does not have to walk in darkness.",
                "Sit with this promise slowly; let it become quiet inside you."
            ]
        }

        return lines.enumerated().map { index, text in
            BibleVerse(
                id: "\(chapterId).\(index + 1)",
                bibleId: mockBibleId,
                chapterId: chapterId,
                reference: "\(reference):\(index + 1)",
                text: text,
                verseNumber: index + 1,
                translation: "AGAPE"
            )
        }
    }

    private func bookName(for id: String) -> String {
        switch id {
        case "GEN": return "Genesis"
        case "PSA": return "Psalm"
        case "PRO": return "Proverbs"
        case "MAT": return "Matthew"
        case "JHN": return "John"
        case "ROM": return "Romans"
        case "PHP": return "Philippians"
        default: return id
        }
    }

    private func chapterReference(for chapterId: String) -> String {
        let parts = chapterId.split(separator: ".")
        guard let book = parts.first, let chapter = parts.last else { return "John 3" }
        return "\(bookName(for: String(book))) \(chapter)"
    }
}

