import Foundation

final class APIBibleService: BibleContentService {
    private let baseURL = URL(string: "https://rest.api.bible/v1")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchAvailableBibles() async throws -> [BibleVersion] {
        let data = try await requestData(path: "/bibles")
        let response = try JSONDecoder().decode(APIBibleList<APIBibleBibleDTO>.self, from: data)
        let versions = response.data.map { $0.version }
        guard !versions.isEmpty else {
            throw BibleServiceError.emptyResponse(provider: BibleProvider.apiBible.rawValue)
        }
        return versions
    }

    func fetchBooks(bibleId: String) async throws -> [BibleBook] {
        let data = try await requestData(path: "/bibles/\(bibleId)/books")
        let response = try JSONDecoder().decode(APIBibleList<APIBibleBookDTO>.self, from: data)
        let books = response.data.map { $0.book }
        guard !books.isEmpty else {
            throw BibleServiceError.emptyResponse(provider: BibleProvider.apiBible.rawValue)
        }
        return books
    }

    func fetchChapters(bibleId: String, bookId: String) async throws -> [BibleChapter] {
        let data = try await requestData(path: "/bibles/\(bibleId)/books/\(bookId)/chapters")
        let response = try JSONDecoder().decode(APIBibleList<APIBibleChapterDTO>.self, from: data)
        let chapters = response.data.compactMap { $0.chapter(bookId: bookId) }
        guard !chapters.isEmpty else {
            throw BibleServiceError.emptyResponse(provider: BibleProvider.apiBible.rawValue)
        }
        return chapters
    }

    func fetchChapterContent(bibleId: String, chapterId: String) async throws -> BibleChapterContent {
        var components = URLComponents(url: baseURL.appendingPathComponent("/bibles/\(bibleId)/chapters/\(chapterId)"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "content-type", value: "text"),
            URLQueryItem(name: "include-notes", value: "false"),
            URLQueryItem(name: "include-titles", value: "true"),
            URLQueryItem(name: "include-chapter-numbers", value: "false"),
            URLQueryItem(name: "include-verse-numbers", value: "true")
        ]
        guard let url = components?.url else { throw BibleServiceError.invalidURL }
        let data = try await requestData(url: url)
        let response = try JSONDecoder().decode(APIBibleSingle<APIBibleChapterContentDTO>.self, from: data)
        let text = response.data.content.strippedHTML
        guard !text.isEmpty else {
            throw BibleServiceError.missingContent(provider: BibleProvider.apiBible.rawValue)
        }

        let verses = text
            .split(whereSeparator: \.isNewline)
            .enumerated()
            .map { index, line in
                BibleVerse(
                    id: "\(chapterId).\(index + 1)",
                    bibleId: bibleId,
                    chapterId: chapterId,
                    reference: response.data.reference,
                    text: String(line).trimmingCharacters(in: .whitespacesAndNewlines),
                    verseNumber: index + 1,
                    translation: bibleId
                )
            }

        return BibleChapterContent(
            bibleId: bibleId,
            chapterId: chapterId,
            reference: response.data.reference,
            translation: bibleId,
            verses: verses.isEmpty ? [
                BibleVerse(
                    id: "\(chapterId).1",
                    bibleId: bibleId,
                    chapterId: chapterId,
                    reference: response.data.reference,
                    text: text,
                    verseNumber: 1,
                    translation: bibleId
                )
            ] : verses
        )
    }

    func searchVerses(bibleId: String, query: String) async throws -> [BibleVerse] {
        var components = URLComponents(url: baseURL.appendingPathComponent("/bibles/\(bibleId)/search"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "query", value: query)]
        guard let url = components?.url else { throw BibleServiceError.invalidURL }
        let data = try await requestData(url: url)
        let response = try JSONDecoder().decode(APIBibleSingle<APIBibleSearchDTO>.self, from: data)
        return response.data.verses.map {
            BibleVerse(
                id: $0.id,
                bibleId: bibleId,
                chapterId: $0.chapterId ?? $0.id,
                reference: $0.reference,
                text: $0.text.strippedHTML,
                verseNumber: Int($0.id.split(separator: ".").last ?? "") ?? 1,
                translation: bibleId
            )
        }
    }

    func fetchVerse(bibleId: String, verseId: String) async throws -> BibleVerse {
        let data = try await requestData(path: "/bibles/\(bibleId)/verses/\(verseId)")
        let response = try JSONDecoder().decode(APIBibleSingle<APIBibleVerseDTO>.self, from: data)
        return BibleVerse(
            id: response.data.id,
            bibleId: bibleId,
            chapterId: response.data.chapterId ?? verseId,
            reference: response.data.reference,
            text: response.data.text.strippedHTML,
            verseNumber: Int(response.data.id.split(separator: ".").last ?? "") ?? 1,
            translation: bibleId
        )
    }

    private func requestData(path: String) async throws -> Data {
        try await requestData(url: baseURL.appendingPathComponent(path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))))
    }

    private func requestData(url: URL) async throws -> Data {
        guard !APIKeys.apiBible.isPlaceholderAPIKey else {
            throw BibleServiceError.notConfigured(provider: BibleProvider.apiBible.rawValue)
        }
        var request = URLRequest(url: url)
        request.setValue(APIKeys.apiBible, forHTTPHeaderField: "api-key")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw BibleServiceError.requestFailed(provider: BibleProvider.apiBible.rawValue, statusCode: -1)
        }
        guard (200...299).contains(http.statusCode) else {
            throw BibleServiceError.requestFailed(provider: BibleProvider.apiBible.rawValue, statusCode: http.statusCode)
        }
        return data
    }
}

private struct APIBibleList<T: Decodable>: Decodable {
    let data: [T]
}

private struct APIBibleSingle<T: Decodable>: Decodable {
    let data: T
}

private struct APIBibleLanguageDTO: Decodable {
    let name: String?
    let nameLocal: String?
}

private struct APIBibleBibleDTO: Decodable {
    let id: String
    let abbreviation: String
    let name: String
    let nameLocal: String?
    let language: APIBibleLanguageDTO?

    var version: BibleVersion {
        BibleVersion(
            id: id,
            name: nameLocal ?? name,
            abbreviation: abbreviation.uppercased(),
            language: language?.nameLocal ?? language?.name ?? "Unknown",
            provider: .apiBible
        )
    }
}

private struct APIBibleBookDTO: Decodable {
    let id: String
    let abbreviation: String?
    let name: String

    var book: BibleBook {
        BibleBook(
            id: id,
            name: name,
            abbreviation: abbreviation ?? id,
            testament: Self.oldTestamentIds.contains(id.uppercased()) ? "Old Testament" : "New Testament"
        )
    }

    private static let oldTestamentIds: Set<String> = [
        "GEN", "EXO", "LEV", "NUM", "DEU", "JOS", "JDG", "RUT", "1SA", "2SA", "1KI", "2KI",
        "1CH", "2CH", "EZR", "NEH", "EST", "JOB", "PSA", "PRO", "ECC", "SNG", "ISA", "JER",
        "LAM", "EZK", "DAN", "HOS", "JOL", "AMO", "OBA", "JON", "MIC", "NAM", "HAB", "ZEP",
        "HAG", "ZEC", "MAL"
    ]
}

private struct APIBibleChapterDTO: Decodable {
    let id: String
    let number: String
    let reference: String?

    func chapter(bookId: String) -> BibleChapter? {
        guard let number = Int(number) else { return nil }
        return BibleChapter(id: id, bookId: bookId, number: number, title: reference ?? "\(bookId) \(number)")
    }
}

private struct APIBibleChapterContentDTO: Decodable {
    let id: String
    let reference: String
    let content: String
}

private struct APIBibleSearchDTO: Decodable {
    let query: String?
    let verses: [APIBibleVerseDTO]
}

private struct APIBibleVerseDTO: Decodable {
    let id: String
    let orgId: String?
    let bibleId: String?
    let bookId: String?
    let chapterId: String?
    let reference: String
    let text: String
}

