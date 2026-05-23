import SwiftData
import SwiftUI

struct SavedVersesView: View {
    @Query(sort: \SavedVerse.createdAt, order: .reverse) private var savedVerses: [SavedVerse]
    @State private var searchText = ""

    private var filtered: [SavedVerse] {
        savedVerses.filter {
            searchText.isEmpty ||
            $0.reference.localizedCaseInsensitiveContains(searchText) ||
            $0.text.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List {
            if filtered.isEmpty {
                EmptyStateView(title: "Saved verses will appear here.", message: "Bookmark passages from the Read or Seek tabs.", systemImage: "bookmark")
                    .listRowBackground(Color.clear)
            }
            ForEach(filtered) { verse in
                VStack(alignment: .leading, spacing: 9) {
                    Text(verse.reference)
                        .font(.agapeCaption())
                        .foregroundStyle(AgapeColor.mutedGold)
                    Text(verse.text)
                        .font(.system(size: 17, design: .serif))
                        .lineSpacing(7)
                    Text(verse.translation)
                        .font(.agapeCaption(11))
                        .foregroundStyle(AgapeColor.mutedText)
                }
                .padding(.vertical, 10)
                .listRowBackground(Color.clear)
            }
        }
        .searchable(text: $searchText, prompt: "Search saved verses")
        .navigationTitle("Saved Verses")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink(destination: HighlightsView()) { Image(systemName: "highlighter") }
                NavigationLink(destination: NotesArchiveView()) { Image(systemName: "note.text") }
                NavigationLink(destination: CollectionsView()) { Image(systemName: "folder") }
            }
        }
        .agapeScreen()
    }
}

struct HighlightsView: View {
    @Query(sort: \VerseHighlight.createdAt, order: .reverse) private var highlights: [VerseHighlight]

    var body: some View {
        List {
            if highlights.isEmpty {
                mockHighlight(reference: "John 3:16", text: "For God loved the world with a love beyond measure.", color: "Warm Gold")
                mockHighlight(reference: "Isaiah 41:10", text: "Do not be afraid; you are held.", color: "Deep Blue")
            }
            ForEach(highlights) { highlight in
                highlightRow(reference: highlight.reference, text: highlight.text, color: highlight.colorName)
            }
        }
        .navigationTitle("Highlights")
        .agapeScreen()
    }

    private func mockHighlight(reference: String, text: String, color: String) -> some View {
        highlightRow(reference: reference, text: text, color: color)
    }

    private func highlightRow(reference: String, text: String, color: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color == "Deep Blue" ? AgapeColor.deepNavy : AgapeColor.mutedGold)
                .frame(width: 4)
            VStack(alignment: .leading, spacing: 8) {
                Text(reference)
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedGold)
                Text(text)
                    .font(.agapeBody(15))
                    .foregroundStyle(AgapeColor.warmCream)
            }
        }
        .padding(.vertical, 10)
        .listRowBackground(Color.clear)
    }
}

struct NotesArchiveView: View {
    @Query(sort: \VerseNote.updatedAt, order: .reverse) private var notes: [VerseNote]

    var body: some View {
        List {
            if notes.isEmpty {
                EmptyStateView(title: "Verse notes will appear here.", message: "Attach notes from the highlight menu.", systemImage: "note.text")
                    .listRowBackground(Color.clear)
            }
            ForEach(notes) { note in
                VStack(alignment: .leading, spacing: 8) {
                    Text(note.reference)
                        .font(.agapeCaption())
                        .foregroundStyle(AgapeColor.mutedGold)
                    Text(note.noteText)
                        .font(.agapeBody(15))
                }
                .padding(.vertical, 10)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Notes Archive")
        .agapeScreen()
    }
}

struct CollectionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \VerseCollection.createdAt, order: .reverse) private var collections: [VerseCollection]

    private let defaults = ["Peace", "Strength", "Anxiety", "Leadership", "Healing"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(title: "Collections", subtitle: "Folders for passages you return to.")
                GoldButton(title: "New Collection", systemImage: "folder.badge.plus") {
                    let service = LocalLibraryService(context: modelContext)
                    try? service.createCollection(name: "New Collection", description: "A quiet place for saved verses.")
                }
                if collections.isEmpty {
                    ForEach(defaults, id: \.self) { name in
                        CollectionCard(name: name, count: 0)
                    }
                } else {
                    ForEach(collections) { collection in
                        CollectionCard(name: collection.name, count: collection.verseReferences.count)
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Collections")
        .agapeScreen()
    }
}

