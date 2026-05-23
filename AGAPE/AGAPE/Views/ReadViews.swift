import SwiftData
import SwiftUI

struct ReadHomeView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = ReadViewModel()
    @State private var selectedVerse: BibleVerse?
    @State private var showQuietMode = false
    @State private var showFocusMode = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                if viewModel.isLoading {
                    LoadingView()
                        .frame(height: 320)
                } else if let content = viewModel.content {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(content.verses) { verse in
                            VerseRow(verse: verse)
                                .onTapGesture { selectedVerse = verse }
                        }
                    }
                } else {
                    EmptyStateView(title: "Scripture is resting here.", message: "AGAPE will use mock content if both Bible APIs are unavailable.")
                }

                ReadingToolbar(
                    onSave: saveFirstVerse,
                    onPreferences: {},
                    onQuiet: { showQuietMode = true }
                )
                .padding(.top, 8)
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink(destination: ReadingPreferencesView()) {
                    Image(systemName: "textformat.size")
                }
                NavigationLink(destination: ParallelTranslationView()) {
                    Image(systemName: "rectangle.split.2x1")
                }
                NavigationLink(destination: AudioScriptureView()) {
                    Image(systemName: "headphones")
                }
            }
            ToolbarItem(placement: .topBarLeading) {
                NavigationLink(destination: BookSelectorView(viewModel: viewModel)) {
                    Image(systemName: "books.vertical")
                }
            }
        }
        .sheet(item: $selectedVerse) { verse in
            HighlightMenuView(verse: verse)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showQuietMode) {
            QuietModeView(content: viewModel.content, isPresented: $showQuietMode)
        }
        .fullScreenCover(isPresented: $showFocusMode) {
            VerseFocusView(verse: viewModel.content?.verses.first, isPresented: $showFocusMode)
        }
        .task {
            await viewModel.load(service: appState.bibleService)
        }
        .agapeScreen()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(viewModel.content?.reference ?? "John 3")
                        .font(.agapeTitle(32))
                    Text(viewModel.selectedVersion?.name ?? "Loading translation")
                        .font(.agapeCaption(12))
                        .foregroundStyle(AgapeColor.mutedText)
                }
                Spacer()
                Button {
                    showFocusMode = true
                } label: {
                    Image(systemName: "sparkle.magnifyingglass")
                        .foregroundStyle(AgapeColor.mutedGold)
                }
            }

            Menu {
                ForEach(viewModel.versions) { version in
                    if version.isAvailable {
                        Button {
                            Task { await viewModel.selectVersion(version, service: appState.bibleService) }
                        } label: {
                            Label(version.abbreviation, systemImage: version.isPreferredTagalogVersion ? "star.fill" : "book")
                        }
                    } else {
                        Button("ASND Unavailable in API") {}
                        Link("Open in YouVersion", destination: URL(string: "https://www.bible.com")!)
                    }
                }
            } label: {
                HStack {
                    Text(viewModel.selectedVersion?.abbreviation ?? "AGAPE")
                    Image(systemName: "chevron.down")
                }
                .font(.agapeCaption(12))
                .foregroundStyle(AgapeColor.mutedGold)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AgapeColor.surface, in: Capsule())
            }
        }
    }

    private func saveFirstVerse() {
        guard let verse = viewModel.content?.verses.first else { return }
        let service = LocalLibraryService(context: modelContext)
        try? service.saveVerse(verse, bookId: viewModel.selectedBook?.id ?? "")
    }
}

struct BookSelectorView: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject var viewModel: ReadViewModel
    @State private var searchText = ""
    @State private var testament = "Old Testament"

    private var filteredBooks: [BibleBook] {
        viewModel.books.filter { book in
            (testament == "All" || book.testament == testament) &&
            (searchText.isEmpty || book.name.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        List {
            Picker("Testament", selection: $testament) {
                Text("Old Testament").tag("Old Testament")
                Text("New Testament").tag("New Testament")
                Text("All").tag("All")
            }
            .pickerStyle(.segmented)
            .listRowBackground(Color.clear)

            ForEach(filteredBooks) { book in
                NavigationLink(destination: ChapterSelectorView(viewModel: viewModel, book: book)) {
                    BookRow(book: book)
                }
                .simultaneousGesture(TapGesture().onEnded {
                    Task { await viewModel.selectBook(book, service: appState.bibleService) }
                })
                .listRowBackground(Color.clear)
            }
        }
        .searchable(text: $searchText, prompt: "Search books")
        .navigationTitle("Books")
        .agapeScreen()
    }
}

struct ChapterSelectorView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: ReadViewModel
    var book: BibleBook

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SectionHeader(title: book.name, subtitle: "Choose a chapter")
                ChapterGrid(chapters: viewModel.chapters, selectedChapterId: viewModel.selectedChapter?.id) { chapter in
                    Task {
                        await viewModel.selectChapter(chapter, service: appState.bibleService)
                        dismiss()
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Chapters")
        .agapeScreen()
    }
}

struct VerseFocusView: View {
    var verse: BibleVerse?
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            AmbientBackground()
            VStack(spacing: 28) {
                Spacer()
                Text(verse?.reference ?? "John 3:16")
                    .font(.agapeCaption(13))
                    .foregroundStyle(AgapeColor.mutedGold)
                Text(verse?.text ?? "Sit with this verse slowly; let grace become quiet inside you.")
                    .font(.agapeTitle(30))
                    .lineSpacing(8)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 26)
                Spacer()
                HStack(spacing: 30) {
                    Button("Save") {}
                    ShareLink(item: verse?.text ?? "AGAPE")
                    Button("Reflect") {}
                }
                .font(.agapeCaption(13))
                .foregroundStyle(AgapeColor.mutedGold)
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.title3)
                        .foregroundStyle(AgapeColor.mutedGold)
                        .padding(20)
                }
            }
        }
    }
}

struct HighlightMenuView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    var verse: BibleVerse
    @State private var noteText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScriptureCard(verse: verse)

                    SectionHeader(title: "Highlight", subtitle: "Choose a quiet marker")
                    HStack(spacing: 14) {
                        highlightButton("Warm Gold", color: AgapeColor.mutedGold)
                        highlightButton("Cream", color: AgapeColor.warmCream)
                        highlightButton("Deep Blue", color: AgapeColor.deepNavy)
                        highlightButton("None", color: AgapeColor.surface)
                    }

                    TextField("Add a note", text: $noteText, axis: .vertical)
                        .lineLimit(3...6)
                        .padding()
                        .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))

                    GoldButton(title: "Save to Collection", systemImage: "folder.badge.plus") {
                        let service = LocalLibraryService(context: modelContext)
                        try? service.saveVerse(verse)
                        dismiss()
                    }
                    AgapeButton(title: "Reflect on Verse", systemImage: "square.and.pencil") {
                        let service = LocalLibraryService(context: modelContext)
                        if !noteText.isEmpty { try? service.addNote(noteText, to: verse) }
                        dismiss()
                    }
                    ShareLink(item: verse.text) {
                        Label("Copy or Share", systemImage: "square.and.arrow.up")
                            .font(.agapeCaption(14))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .foregroundStyle(AgapeColor.mutedGold)
                }
                .padding(AgapeSpacing.page)
            }
            .navigationTitle("Highlight Menu")
            .agapeScreen()
        }
    }

    private func highlightButton(_ name: String, color: Color) -> some View {
        Button {
            let service = LocalLibraryService(context: modelContext)
            try? service.highlightVerse(verse, colorName: name)
            dismiss()
        } label: {
            Circle()
                .fill(color.opacity(0.85))
                .overlay(Circle().stroke(AgapeColor.divider))
                .frame(width: 42, height: 42)
                .accessibilityLabel(name)
        }
    }
}

struct ReadingPreferencesView: View {
    @State private var fontSize = 20.0
    @State private var lineSpacing = 9.0
    @State private var useSerif = true
    @State private var theme = "Midnight"
    @State private var immersive = false
    @State private var goldAccent = true

    var body: some View {
        Form {
            Section("Typography") {
                PreferenceRow(title: "Font Size", subtitle: "\(Int(fontSize)) pt") {
                    Slider(value: $fontSize, in: 16...30)
                        .frame(width: 150)
                }
                PreferenceRow(title: "Line Spacing", subtitle: "\(Int(lineSpacing))") {
                    Slider(value: $lineSpacing, in: 4...16)
                        .frame(width: 150)
                }
                Toggle("Serif Reading Font", isOn: $useSerif)
            }
            Section("Atmosphere") {
                Picker("Theme", selection: $theme) {
                    ForEach(["Midnight", "Navy", "Warm", "Paper"], id: \.self) { Text($0) }
                }
                Toggle("Immersive Mode", isOn: $immersive)
                Toggle("Gold Accent", isOn: $goldAccent)
            }
            Section("Preview") {
                Text("The words are given room to breathe, and the page grows quiet around them.")
                    .font(.system(size: fontSize, design: useSerif ? .serif : .default))
                    .lineSpacing(lineSpacing)
                    .foregroundStyle(AgapeColor.warmCream)
            }
        }
        .navigationTitle("Reading Preferences")
        .agapeScreen()
    }
}

struct ParallelTranslationView: View {
    private let translations = [
        ("KJV", "For God so loved the world, that he gave his only begotten Son..."),
        ("WEB", "For God so loved the world, that he gave his one and only Son..."),
        ("ESV", "Requires licensed Bible source/API."),
        ("NIV", "Requires licensed Bible source/API.")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Parallel Translation", subtitle: "Compare available licensed sources")
                ForEach(translations, id: \.0) { item in
                    QuietCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(item.0)
                                .font(.agapeCaption())
                                .foregroundStyle(AgapeColor.mutedGold)
                            Text(item.1)
                                .font(.system(size: 18, design: .serif))
                                .lineSpacing(8)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Translations")
        .agapeScreen()
    }
}

struct AudioScriptureView: View {
    @State private var isPlaying = false
    @State private var progress = 0.34
    @State private var sleepTimer = "30 min"
    @State private var ambientSound = "Rain"

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            SectionHeader(title: "John 3", subtitle: "New International Version")
                .quietCardStyle()
            HStack(spacing: 36) {
                Button { progress = max(0, progress - 0.08) } label: { Image(systemName: "backward.fill") }
                Button { isPlaying.toggle() } label: {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 54))
                }
                Button { progress = min(1, progress + 0.08) } label: { Image(systemName: "forward.fill") }
            }
            .font(.title2)
            .foregroundStyle(AgapeColor.mutedGold)
            Slider(value: $progress)
                .tint(AgapeColor.mutedGold)
            Picker("Sleep Timer", selection: $sleepTimer) {
                ForEach(["Off", "15 min", "30 min", "60 min"], id: \.self) { Text($0) }
            }
            Picker("Ambient Sound", selection: $ambientSound) {
                ForEach(["Rain", "Silence", "Library"], id: \.self) { Text($0) }
            }
            Spacer()
        }
        .padding(AgapeSpacing.page)
        .navigationTitle("Audio Scripture")
        .agapeScreen()
    }
}

struct QuietModeView: View {
    var content: BibleChapterContent?
    @Binding var isPresented: Bool
    @State private var controlsVisible = true

    var body: some View {
        ZStack {
            AmbientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text(content?.reference ?? "Matthew 11:28")
                        .font(.agapeCaption())
                        .foregroundStyle(AgapeColor.mutedGold)
                    ForEach(content?.verses ?? []) { verse in
                        VerseRow(verse: verse)
                    }
                }
                .padding(28)
                .padding(.top, 60)
            }
            if controlsVisible {
                VStack {
                    HStack {
                        Button { isPresented = false } label: { Image(systemName: "xmark") }
                        Spacer()
                    }
                    Spacer()
                }
                .font(.title3)
                .foregroundStyle(AgapeColor.mutedGold)
                .padding(24)
            }
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.25)) {
                controlsVisible.toggle()
            }
        }
    }
}
