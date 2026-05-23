import Foundation
import SwiftData

@MainActor
protocol ReflectionService {
    func saveReflection(title: String, content: String, mood: String, tags: [String], attachedVerse: BibleVerse?) throws
    func attachVerse(_ verse: BibleVerse, to reflection: ReflectionEntry) throws
    func fetchTimeline(context: ModelContext) throws -> [ReflectionEntry]
}

@MainActor
final class LocalReflectionService: ReflectionService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func saveReflection(title: String, content: String, mood: String, tags: [String], attachedVerse: BibleVerse?) throws {
        let entry = ReflectionEntry(
            title: title.isEmpty ? "Untitled Reflection" : title,
            content: content,
            mood: mood,
            tags: tags,
            attachedVerseReference: attachedVerse?.reference,
            attachedVerseText: attachedVerse?.text
        )
        context.insert(entry)
        try context.save()
    }

    func attachVerse(_ verse: BibleVerse, to reflection: ReflectionEntry) throws {
        reflection.attachedVerseReference = verse.reference
        reflection.attachedVerseText = verse.text
        reflection.updatedAt = Date()
        try context.save()
    }

    func fetchTimeline(context: ModelContext) throws -> [ReflectionEntry] {
        let descriptor = FetchDescriptor<ReflectionEntry>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return try context.fetch(descriptor)
    }
}

@MainActor
protocol LibraryService {
    func saveVerse(_ verse: BibleVerse, bookId: String) throws
    func highlightVerse(_ verse: BibleVerse, colorName: String) throws
    func addNote(_ text: String, to verse: BibleVerse) throws
    func createCollection(name: String, description: String) throws
}

@MainActor
final class LocalLibraryService: LibraryService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func saveVerse(_ verse: BibleVerse, bookId: String = "") throws {
        context.insert(SavedVerse(
            bibleId: verse.bibleId,
            bookId: bookId,
            chapterId: verse.chapterId,
            verseId: verse.id,
            reference: verse.reference,
            text: verse.text,
            translation: verse.translation
        ))
        try context.save()
    }

    func highlightVerse(_ verse: BibleVerse, colorName: String) throws {
        context.insert(VerseHighlight(
            verseId: verse.id,
            reference: verse.reference,
            text: verse.text,
            colorName: colorName
        ))
        try context.save()
    }

    func addNote(_ text: String, to verse: BibleVerse) throws {
        context.insert(VerseNote(
            verseId: verse.id,
            reference: verse.reference,
            noteText: text
        ))
        try context.save()
    }

    func createCollection(name: String, description: String = "") throws {
        context.insert(VerseCollection(name: name, descriptionText: description))
        try context.save()
    }
}

