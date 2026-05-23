import Foundation

final class YouVersionService: BibleContentService {
    private let baseURL = URL(string: "https://api.youversion.com/v1")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchAvailableBibles() async throws -> [BibleVersion] {
        let versions: [BibleVersion] = try await firstSuccessfulList([
            "/bibles",
            "/versions",
            "/bible/versions"
        ]) { data in
            let decoded = try JSONDecoder().decode(YouVersionList<YouVersionBibleDTO>.self, from: data)
            return decoded.values.compactMap { $0.version }
        }

        guard !versions.isEmpty else {
            throw BibleServiceError.emptyResponse(provider: BibleProvider.youVersion.rawValue)
        }

        return versions.map { version in
            var copy = version
            copy.isPreferredTagalogVersion = Self.isPreferredTagalog(version)
            return copy
        }
    }

    func fetchBible(versionId: String) async throws -> BibleVersion {
        let data = try await requestData(path: "/bibles/\(versionId)")
        let decoded = try JSONDecoder().decode(YouVersionSingle<YouVersionBibleDTO>.self, from: data)
        guard let version = decoded.value.version else {
            throw BibleServiceError.decodingFailed(provider: BibleProvider.youVersion.rawValue)
        }
        return version
    }

    func fetchBooks(versionId: String) async throws -> [BibleBook] {
        try await fetchBooks(bibleId: versionId)
    }

    func fetchBooks(bibleId: String) async throws -> [BibleBook] {
        let data = try await requestData(path: "/bibles/\(bibleId)/books")
        let decoded = try JSONDecoder().decode(YouVersionList<YouVersionBookDTO>.self, from: data)
        let books = decoded.values.compactMap { $0.book }
        guard !books.isEmpty else {
            throw BibleServiceError.emptyResponse(provider: BibleProvider.youVersion.rawValue)
        }
        return books
    }

    func fetchChapters(versionId: String, bookUSFM: String) async throws -> [BibleChapter] {
        try await fetchChapters(bibleId: versionId, bookId: bookUSFM)
    }

    func fetchChapters(bibleId: String, bookId: String) async throws -> [BibleChapter] {
        let data = try await requestData(path: "/bibles/\(bibleId)/books/\(bookId)/chapters")
        let decoded = try JSONDecoder().decode(YouVersionList<YouVersionChapterDTO>.self, from: data)
        let chapters = decoded.values.compactMap { $0.chapter(bookId: bookId) }
        guard !chapters.isEmpty else {
            throw BibleServiceError.emptyResponse(provider: BibleProvider.youVersion.rawValue)
        }
        return chapters
    }

    func fetchChapterVerses(versionId: String, bookUSFM: String, chapterNumber: Int) async throws -> [BibleVerse] {
        let chapterId = "\(bookUSFM).\(chapterNumber)"
        return try await fetchChapterContent(bibleId: versionId, chapterId: chapterId).verses
    }

    func fetchPassage(versionId: String, passageId: String) async throws -> BibleChapterContent {
        try await fetchChapterContent(bibleId: versionId, chapterId: passageId)
    }

    func fetchChapterContent(bibleId: String, chapterId: String) async throws -> BibleChapterContent {
        let encoded = chapterId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? chapterId
        let data = try await requestData(path: "/bibles/\(bibleId)/passages/\(encoded)")
        let decoded = try JSONDecoder().decode(YouVersionSingle<YouVersionPassageDTO>.self, from: data)
        guard let content = decoded.value.content, !content.isEmpty else {
            throw BibleServiceError.missingContent(provider: BibleProvider.youVersion.rawValue)
        }

        let reference = decoded.value.reference ?? chapterId
        let verse = BibleVerse(
            id: "\(chapterId).1",
            bibleId: bibleId,
            chapterId: chapterId,
            reference: reference,
            text: content.strippedHTML,
            verseNumber: 1,
            translation: decoded.value.versionAbbreviation ?? "YV"
        )
        return BibleChapterContent(
            bibleId: bibleId,
            chapterId: chapterId,
            reference: reference,
            translation: verse.translation,
            verses: [verse]
        )
    }

    func searchVerses(bibleId: String, query: String) async throws -> [BibleVerse] {
        var components = URLComponents(url: baseURL.appendingPathComponent("/bibles/\(bibleId)/search"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "query", value: query)]
        guard let url = components?.url else { throw BibleServiceError.invalidURL }
        let data = try await requestData(url: url)
        let decoded = try JSONDecoder().decode(YouVersionList<YouVersionPassageDTO>.self, from: data)
        return decoded.values.enumerated().map { index, dto in
            BibleVerse(
                id: dto.id ?? UUID().uuidString,
                bibleId: bibleId,
                chapterId: dto.chapterId ?? dto.reference ?? "search",
                reference: dto.reference ?? "Search Result",
                text: (dto.content ?? "").strippedHTML,
                verseNumber: index + 1,
                translation: dto.versionAbbreviation ?? "YV"
            )
        }
    }

    func fetchVerse(bibleId: String, verseId: String) async throws -> BibleVerse {
        let content = try await fetchChapterContent(bibleId: bibleId, chapterId: verseId)
        guard let verse = content.verses.first else {
            throw BibleServiceError.missingContent(provider: BibleProvider.youVersion.rawValue)
        }
        return verse
    }

    private func requestData(path: String) async throws -> Data {
        try await requestData(url: baseURL.appendingPathComponent(path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))))
    }

    private func requestData(url: URL) async throws -> Data {
        guard !APIKeys.youVersionAppKey.isPlaceholderAPIKey else {
            throw BibleServiceError.notConfigured(provider: BibleProvider.youVersion.rawValue)
        }
        var request = URLRequest(url: url)
        request.setValue(APIKeys.youVersionAppKey, forHTTPHeaderField: "X-YVP-App-Key")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw BibleServiceError.requestFailed(provider: BibleProvider.youVersion.rawValue, statusCode: -1)
        }
        guard (200...299).contains(http.statusCode) else {
            throw BibleServiceError.requestFailed(provider: BibleProvider.youVersion.rawValue, statusCode: http.statusCode)
        }
        return data
    }

    private func firstSuccessfulList<T>(
        _ paths: [String],
        decode: (Data) throws -> [T]
    ) async throws -> [T] {
        var lastError: Error?
        for path in paths {
            do {
                let data = try await requestData(path: path)
                let decoded = try decode(data)
                if !decoded.isEmpty { return decoded }
            } catch {
                lastError = error
            }
        }
        throw lastError ?? BibleServiceError.emptyResponse(provider: BibleProvider.youVersion.rawValue)
    }

    private static func isPreferredTagalog(_ version: BibleVersion) -> Bool {
        let haystack = "\(version.name) \(version.abbreviation) \(version.language)".lowercased()
        return ["asd", "asnd", "ang salita ng diyos", "ang salita ng dios", "tagalog contemporary bible", "filipino", "tagalog"]
            .contains { haystack.contains($0) }
    }
}

private struct YouVersionList<T: Decodable>: Decodable {
    let values: [T]

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        for key in ["data", "items", "bibles", "versions", "results"] {
            if let decoded = try? container.decode([T].self, forKey: DynamicCodingKey(key)) {
                values = decoded
                return
            }
        }
        if let single = try? T(from: decoder) {
            values = [single]
        } else {
            values = []
        }
    }
}

private struct YouVersionSingle<T: Decodable>: Decodable {
    let value: T

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        for key in ["data", "item", "bible", "passage"] {
            if let decoded = try? container.decode(T.self, forKey: DynamicCodingKey(key)) {
                value = decoded
                return
            }
        }
        value = try T(from: decoder)
    }
}

private struct DynamicCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?

    init(_ stringValue: String) {
        self.stringValue = stringValue
    }

    init?(stringValue: String) {
        self.stringValue = stringValue
    }

    init?(intValue: Int) {
        self.stringValue = "\(intValue)"
        self.intValue = intValue
    }
}

private struct YouVersionBibleDTO: Decodable {
    let id: String?
    let name: String?
    let title: String?
    let abbreviation: String?
    let language: String?
    let languageName: String?

    var version: BibleVersion? {
        guard let id else { return nil }
        return BibleVersion(
            id: id,
            name: name ?? title ?? abbreviation ?? id,
            abbreviation: abbreviation ?? id.uppercased(),
            language: languageName ?? language ?? "Unknown",
            provider: .youVersion
        )
    }
}

private struct YouVersionBookDTO: Decodable {
    let id: String?
    let usfm: String?
    let name: String?
    let abbreviation: String?
    let testament: String?

    var book: BibleBook? {
        guard let id = usfm ?? id else { return nil }
        return BibleBook(
            id: id,
            name: name ?? id,
            abbreviation: abbreviation ?? id,
            testament: testament ?? "Bible"
        )
    }
}

private struct YouVersionChapterDTO: Decodable {
    let id: String?
    let number: Int?
    let chapter: Int?
    let reference: String?

    func chapter(bookId: String) -> BibleChapter? {
        let value = number ?? chapter ?? Int(id?.split(separator: ".").last ?? "") ?? 1
        return BibleChapter(
            id: id ?? "\(bookId).\(value)",
            bookId: bookId,
            number: value,
            title: reference ?? "\(bookId) \(value)"
        )
    }
}

private struct YouVersionPassageDTO: Decodable {
    let id: String?
    let reference: String?
    let content: String?
    let text: String?
    let chapterId: String?
    let versionAbbreviation: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case reference
        case content
        case text
        case chapterId
        case versionAbbreviation
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try? container.decode(String.self, forKey: .id)
        reference = try? container.decode(String.self, forKey: .reference)
        let decodedContent = try? container.decode(String.self, forKey: .content)
        text = try? container.decode(String.self, forKey: .text)
        content = decodedContent ?? text
        chapterId = try? container.decode(String.self, forKey: .chapterId)
        versionAbbreviation = try? container.decode(String.self, forKey: .versionAbbreviation)
    }
}

