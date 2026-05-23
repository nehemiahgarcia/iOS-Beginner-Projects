import Foundation

@MainActor
final class ReadViewModel: ObservableObject {
    @Published var versions: [BibleVersion] = []
    @Published var books: [BibleBook] = []
    @Published var chapters: [BibleChapter] = []
    @Published var selectedVersion: BibleVersion?
    @Published var selectedBook: BibleBook?
    @Published var selectedChapter: BibleChapter?
    @Published var content: BibleChapterContent?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load(service: BibleContentService) async {
        guard content == nil else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            versions = try await service.fetchAvailableBibles()
            selectedVersion = versions.first(where: { $0.isPreferredTagalogVersion && $0.isAvailable }) ??
                versions.first(where: \.isAvailable) ??
                versions.first
            let bibleId = selectedVersion?.id ?? "mock-agape"
            books = try await service.fetchBooks(bibleId: bibleId)
            selectedBook = books.first(where: { $0.id == "JHN" }) ?? books.first
            let bookId = selectedBook?.id ?? "JHN"
            chapters = try await service.fetchChapters(bibleId: bibleId, bookId: bookId)
            selectedChapter = chapters.first(where: { $0.number == 3 }) ?? chapters.first
            content = try await service.fetchChapterContent(bibleId: bibleId, chapterId: selectedChapter?.id ?? "JHN.3")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func selectVersion(_ version: BibleVersion, service: BibleContentService) async {
        selectedVersion = version
        content = nil
        await load(service: service)
    }

    func selectBook(_ book: BibleBook, service: BibleContentService) async {
        selectedBook = book
        let bibleId = selectedVersion?.id ?? "mock-agape"
        do {
            chapters = try await service.fetchChapters(bibleId: bibleId, bookId: book.id)
            selectedChapter = chapters.first
            if let chapter = selectedChapter {
                content = try await service.fetchChapterContent(bibleId: bibleId, chapterId: chapter.id)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func selectChapter(_ chapter: BibleChapter, service: BibleContentService) async {
        selectedChapter = chapter
        let bibleId = selectedVersion?.id ?? "mock-agape"
        do {
            content = try await service.fetchChapterContent(bibleId: bibleId, chapterId: chapter.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

