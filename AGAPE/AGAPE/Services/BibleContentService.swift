import Foundation

protocol BibleContentService {
    func fetchAvailableBibles() async throws -> [BibleVersion]
    func fetchBooks(bibleId: String) async throws -> [BibleBook]
    func fetchChapters(bibleId: String, bookId: String) async throws -> [BibleChapter]
    func fetchChapterContent(bibleId: String, chapterId: String) async throws -> BibleChapterContent
    func searchVerses(bibleId: String, query: String) async throws -> [BibleVerse]
    func fetchVerse(bibleId: String, verseId: String) async throws -> BibleVerse
}

enum BibleServiceError: LocalizedError {
    case notConfigured(provider: String)
    case invalidURL
    case requestFailed(provider: String, statusCode: Int)
    case emptyResponse(provider: String)
    case decodingFailed(provider: String)
    case missingContent(provider: String)

    var errorDescription: String? {
        switch self {
        case .notConfigured(let provider):
            return "\(provider) is not configured."
        case .invalidURL:
            return "The Bible API URL could not be created."
        case .requestFailed(let provider, let statusCode):
            return "\(provider) request failed with status \(statusCode)."
        case .emptyResponse(let provider):
            return "\(provider) returned an empty response."
        case .decodingFailed(let provider):
            return "\(provider) response could not be decoded."
        case .missingContent(let provider):
            return "\(provider) did not return usable Bible content."
        }
    }
}

final class BibleProviderRouter: BibleContentService {
    private let primary: BibleContentService
    private let secondary: BibleContentService
    private let fallback: BibleContentService

    init(
        primary: BibleContentService = YouVersionService(),
        secondary: BibleContentService = APIBibleService(),
        fallback: BibleContentService = MockBibleService()
    ) {
        self.primary = primary
        self.secondary = secondary
        self.fallback = fallback
    }

    func fetchAvailableBibles() async throws -> [BibleVersion] {
        try await route(
            primary: { try await primary.fetchAvailableBibles() },
            secondary: { try await secondary.fetchAvailableBibles() },
            fallback: { try await fallback.fetchAvailableBibles() }
        )
    }

    func fetchBooks(bibleId: String) async throws -> [BibleBook] {
        try await route(
            primary: { try await primary.fetchBooks(bibleId: bibleId) },
            secondary: { try await secondary.fetchBooks(bibleId: bibleId) },
            fallback: { try await fallback.fetchBooks(bibleId: bibleId) }
        )
    }

    func fetchChapters(bibleId: String, bookId: String) async throws -> [BibleChapter] {
        try await route(
            primary: { try await primary.fetchChapters(bibleId: bibleId, bookId: bookId) },
            secondary: { try await secondary.fetchChapters(bibleId: bibleId, bookId: bookId) },
            fallback: { try await fallback.fetchChapters(bibleId: bibleId, bookId: bookId) }
        )
    }

    func fetchChapterContent(bibleId: String, chapterId: String) async throws -> BibleChapterContent {
        try await route(
            primary: { try await primary.fetchChapterContent(bibleId: bibleId, chapterId: chapterId) },
            secondary: { try await secondary.fetchChapterContent(bibleId: bibleId, chapterId: chapterId) },
            fallback: { try await fallback.fetchChapterContent(bibleId: bibleId, chapterId: chapterId) }
        )
    }

    func searchVerses(bibleId: String, query: String) async throws -> [BibleVerse] {
        try await route(
            primary: { try await primary.searchVerses(bibleId: bibleId, query: query) },
            secondary: { try await secondary.searchVerses(bibleId: bibleId, query: query) },
            fallback: { try await fallback.searchVerses(bibleId: bibleId, query: query) }
        )
    }

    func fetchVerse(bibleId: String, verseId: String) async throws -> BibleVerse {
        try await route(
            primary: { try await primary.fetchVerse(bibleId: bibleId, verseId: verseId) },
            secondary: { try await secondary.fetchVerse(bibleId: bibleId, verseId: verseId) },
            fallback: { try await fallback.fetchVerse(bibleId: bibleId, verseId: verseId) }
        )
    }

    private func route<T>(
        primary: () async throws -> T,
        secondary: () async throws -> T,
        fallback: () async throws -> T
    ) async throws -> T {
        do {
            return try await primary()
        } catch {
            do {
                return try await secondary()
            } catch {
                return try await fallback()
            }
        }
    }
}

extension String {
    var isPlaceholderAPIKey: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        contains("PASTE_") ||
        contains("YOUR_")
    }

    var strippedHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&#8217;", with: "'")
            .replacingOccurrences(of: "&#8220;", with: "\"")
            .replacingOccurrences(of: "&#8221;", with: "\"")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

