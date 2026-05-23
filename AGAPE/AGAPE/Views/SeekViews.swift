import SwiftData
import SwiftUI

struct SeekHomeView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = SeekViewModel()
    @State private var navigateToResults = false

    private let prompts = ["Anxiety", "Loneliness", "Strength", "Overthinking", "Purpose", "Grief", "Peace", "Waiting"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SectionHeader(title: "What is on\nyour heart today?", subtitle: "Type how you feel, then seek Scripture gently.")

                TextField("Type how you feel...", text: $viewModel.query, axis: .vertical)
                    .lineLimit(4...8)
                    .font(.agapeBody(17))
                    .padding()
                    .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                    ForEach(prompts, id: \.self) { prompt in
                        MoodChip(title: prompt, isSelected: viewModel.query == prompt) {
                            viewModel.query = prompt
                        }
                    }
                }

                GoldButton(title: "Seek Scripture", systemImage: "sparkle.magnifyingglass") {
                    Task {
                        await viewModel.seek(service: appState.seekService)
                        saveQuery()
                        navigateToResults = viewModel.response != nil
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Seek")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink(destination: SearchHistoryView()) { Image(systemName: "clock") }
                NavigationLink(destination: AIConversationView(viewModel: viewModel)) { Image(systemName: "bubble.left.and.bubble.right") }
            }
        }
        .navigationDestination(isPresented: $navigateToResults) {
            SeekResultsView(response: viewModel.response)
        }
        .agapeScreen()
    }

    private func saveQuery() {
        guard !viewModel.query.isEmpty else { return }
        modelContext.insert(SeekQuery(queryText: viewModel.query, mood: viewModel.query.lowercased()))
        if let response = viewModel.response, let first = response.verses.first {
            modelContext.insert(SeekResultRecord(
                queryText: response.query,
                verseReference: first.reference,
                verseText: first.text,
                reflectionText: response.reflectionText,
                encouragementText: response.encouragementText
            ))
        }
        try? modelContext.save()
    }
}

struct SeekResultsView: View {
    var response: SeekResponse?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(
                    title: "You searched for\n\(response?.query.lowercased() ?? "peace")",
                    subtitle: response?.isSafetyResponse == true ? "Immediate support matters." : "Verses for you"
                )

                if response?.isSafetyResponse == true {
                    EmptyStateView(
                        title: "Please reach out now.",
                        message: response?.reflectionText ?? "Contact local emergency services or a trusted person immediately.",
                        systemImage: "heart"
                    )
                } else {
                    ForEach(response?.verses ?? []) { verse in
                        NavigationLink(destination: VerseComparisonView(verse: verse)) {
                            ScriptureCard(verse: verse)
                        }
                        .buttonStyle(.plain)
                    }
                }

                QuietCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reflection")
                            .font(.agapeCaption())
                            .foregroundStyle(AgapeColor.mutedGold)
                        Text(response?.reflectionText ?? "You may want to sit with this verse.")
                            .font(.agapeBody(16))
                            .lineSpacing(6)
                        Divider().overlay(AgapeColor.divider)
                        Text(response?.encouragementText ?? "Grace meets you gently here.")
                            .font(.agapeBody(15))
                            .foregroundStyle(AgapeColor.mutedText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                QuietCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Suggested Prayer")
                            .font(.agapeCaption())
                            .foregroundStyle(AgapeColor.mutedGold)
                        Text(response?.suggestedPrayer ?? "Lord, meet me in this quiet place.")
                            .font(.system(size: 18, design: .serif))
                            .lineSpacing(8)
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Results")
        .agapeScreen()
    }
}

struct VerseComparisonView: View {
    var verse: BibleVerse

    private var comparisons: [(String, String)] {
        [
            (verse.translation, verse.text),
            ("KJV", "Public-domain comparison placeholder for \(verse.reference)."),
            ("ASND", "Unavailable in API. Open in YouVersion."),
            ("NIV", "Requires licensed Bible source/API.")
        ]
    }

    var body: some View {
        TabView {
            ForEach(comparisons, id: \.0) { item in
                VStack(spacing: 18) {
                    Text(item.0)
                        .font(.agapeCaption())
                        .foregroundStyle(AgapeColor.mutedGold)
                    Text(item.1)
                        .font(.agapeTitle(27))
                        .lineSpacing(8)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Button("Save Preferred Translation") {}
                        .font(.agapeCaption())
                        .foregroundStyle(AgapeColor.mutedGold)
                }
                .padding()
            }
        }
        .tabViewStyle(.page)
        .navigationTitle(verse.reference)
        .agapeScreen()
    }
}

struct AIConversationView: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject var viewModel: SeekViewModel
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if viewModel.messages.isEmpty {
                        EmptyStateView(title: "AGAPE Seek", message: "Share what feels heavy. The response will stay gentle and Scripture-centered.", systemImage: "bubble.left")
                    }
                    ForEach(viewModel.messages) { message in
                        conversationBubble(message)
                    }
                    if let verse = viewModel.response?.verses.first {
                        ScriptureCard(verse: verse)
                    }
                }
                .padding(AgapeSpacing.page)
            }

            HStack(spacing: 10) {
                TextField("Write your heart...", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(12)
                    .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))
                Button {
                    let text = draft
                    draft = ""
                    Task { await viewModel.continueConversation(text, service: appState.seekService) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AgapeColor.mutedGold)
                }
            }
            .padding()
            .background(AgapeColor.background.opacity(0.9))
        }
        .navigationTitle("AGAPE Seek")
        .agapeScreen()
    }

    private func conversationBubble(_ message: SeekMessage) -> some View {
        Text(message.text)
            .font(.agapeBody(15))
            .lineSpacing(5)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(message.role == .user ? AgapeColor.elevatedSurface : AgapeColor.surface)
            )
    }
}

struct SearchHistoryView: View {
    @Query(sort: \SeekQuery.createdAt, order: .reverse) private var queries: [SeekQuery]

    var body: some View {
        List {
            if queries.isEmpty {
                EmptyStateView(title: "Your searches will appear here.", message: "Seek is quiet until you need it.", systemImage: "clock")
                    .listRowBackground(Color.clear)
            }
            ForEach(queries) { query in
                VStack(alignment: .leading, spacing: 5) {
                    Text(query.queryText)
                        .font(.agapeBody(16))
                    Text(query.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.agapeCaption(11))
                        .foregroundStyle(AgapeColor.mutedText)
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("History")
        .agapeScreen()
    }
}
