import SwiftUI
import SwiftData

struct JournalView: View {
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @Query(sort: \DailyReview.date, order: .reverse) private var reviews: [DailyReview]
    @Query(sort: \UrgeLog.date, order: .reverse) private var urges: [UrgeLog]
    @Query(sort: \RelapseLog.date, order: .reverse) private var relapses: [RelapseLog]

    @State private var showNewEntry = false
    @State private var filter = "All"

    private let filters = ["All", "Wins", "Urges", "Notes", "Relapses"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(filters, id: \.self) { item in
                                SelectableChip(title: item, isSelected: filter == item, systemImage: nil) {
                                    filter = item
                                }
                            }
                        }
                    }

                    if filteredItems.isEmpty {
                        EmptyStateView(
                            icon: "book.closed.fill",
                            title: "No entries yet",
                            message: "Your reviews, urge logs, relapse autopsies, and private notes will appear here."
                        )
                        .padding(.top, 28)
                    } else {
                        ForEach(groupedItems.keys.sorted(by: sortSection), id: \.self) { section in
                            VStack(alignment: .leading, spacing: 12) {
                                Text(section)
                                    .font(.headline)
                                    .foregroundStyle(SteadyTheme.secondaryText)
                                ForEach(groupedItems[section] ?? []) { item in
                                    NavigationLink {
                                        if let entry = item.entry {
                                            JournalEntryDetailView(entry: entry)
                                        } else {
                                            TimelineDetailView(item: item)
                                        }
                                    } label: {
                                        JournalEntryCard(
                                            title: item.title,
                                            subtitle: item.subtitle,
                                            preview: item.preview,
                                            icon: item.icon,
                                            tint: item.tint
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .toolbar(.hidden, for: .navigationBar)
            .steadyScreenBackground()
            .sheet(isPresented: $showNewEntry) {
                NewJournalEntryView()
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Journal")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                Text("Private notes and pattern history")
                    .font(.subheadline)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            Spacer()

            Button {
                showNewEntry = true
            } label: {
                Image(systemName: "plus")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(SteadyTheme.primaryGradient)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var allItems: [JournalTimelineItem] {
        var items: [JournalTimelineItem] = []

        items += entries.map {
            JournalTimelineItem(
                date: $0.date,
                category: "Notes",
                title: $0.title,
                subtitle: [$0.date.formattedShortDate(), $0.mood, $0.trigger].filter { !$0.isEmpty }.joined(separator: " • "),
                preview: $0.content,
                icon: "note.text",
                tint: SteadyTheme.primaryAccent,
                entry: $0
            )
        }

        items += reviews.map {
            JournalTimelineItem(
                date: $0.date,
                category: "Wins",
                title: "Night review",
                subtitle: "\($0.stayedSteadyStatus) • Difficulty \($0.difficulty)/10",
                preview: $0.note.isEmpty ? "Mood: \($0.mood). Trigger: \($0.trigger). Helped: \($0.copingAction)." : $0.note,
                icon: "moon.stars.fill",
                tint: $0.stayedSteadyStatus == "Stayed steady" ? SteadyTheme.success : SteadyTheme.warning
            )
        }

        items += urges.map {
            JournalTimelineItem(
                date: $0.date,
                category: "Urges",
                title: $0.survived ? "Urge survived" : "Urge logged",
                subtitle: "\($0.date.formattedShortDate()) • \($0.durationMinutes) min",
                preview: "Trigger: \($0.trigger). Action: \($0.copingActionUsed).",
                icon: "waveform.path.ecg",
                tint: SteadyTheme.secondaryAccent
            )
        }

        items += relapses.map {
            JournalTimelineItem(
                date: $0.date,
                category: "Relapses",
                title: $0.relapseType,
                subtitle: "\($0.date.formattedShortDate()) • \($0.emotion)",
                preview: $0.whatHappened.isEmpty ? "Trigger: \($0.trigger). What could help: \($0.whatCouldHelpNextTime)" : $0.whatHappened,
                icon: "heart.slash.fill",
                tint: SteadyTheme.emergencyAccent
            )
        }

        return items.sorted { $0.date > $1.date }
    }

    private var filteredItems: [JournalTimelineItem] {
        guard filter != "All" else { return allItems }
        return allItems.filter { $0.category == filter }
    }

    private var groupedItems: [String: [JournalTimelineItem]] {
        Dictionary(grouping: filteredItems) { item in
            if item.date.isToday {
                return "Today"
            }
            if item.date.isYesterday {
                return "Yesterday"
            }
            return "Earlier"
        }
    }

    private func sortSection(_ lhs: String, _ rhs: String) -> Bool {
        let order = ["Today": 0, "Yesterday": 1, "Earlier": 2]
        return (order[lhs] ?? 9) < (order[rhs] ?? 9)
    }
}

private struct JournalTimelineItem: Identifiable {
    let id = UUID()
    let date: Date
    let category: String
    let title: String
    let subtitle: String
    let preview: String
    let icon: String
    let tint: Color
    let entry: JournalEntry?

    init(
        date: Date,
        category: String,
        title: String,
        subtitle: String,
        preview: String,
        icon: String,
        tint: Color,
        entry: JournalEntry? = nil
    ) {
        self.date = date
        self.category = category
        self.title = title
        self.subtitle = subtitle
        self.preview = preview
        self.icon = icon
        self.tint = tint
        self.entry = entry
    }
}

struct NewJournalEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedPrompt = "What did I actually need today?"
    @State private var content = ""
    @State private var mood = "Calm"
    @State private var trigger = "None"
    @State private var tags = ""

    private let prompts = [
        "What did I actually need today?",
        "What did I feel before the urge?",
        "What helped me survive today?",
        "What lie did my brain tell me?",
        "What will I do differently tomorrow?"
    ]

    private let moods = ["Calm", "Anxious", "Lonely", "Angry", "Tired", "Hopeful"]
    private let triggers = ["None", "Boredom", "Stress", "Loneliness", "Late Night", "Social Media", "Conflict"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    SectionHeader("Private note", subtitle: selectedPrompt)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Prompt")
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.primaryText)
                            Menu {
                                ForEach(prompts, id: \.self) { prompt in
                                    Button(prompt) {
                                        selectedPrompt = prompt
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedPrompt)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(SteadyTheme.primaryText)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundStyle(SteadyTheme.mutedText)
                                }
                                .padding(14)
                                .background(SteadyTheme.elevatedCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                    }

                    GlassCard {
                        TextEditor(text: $content)
                            .frame(minHeight: 210)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(SteadyTheme.primaryText)
                            .overlay(alignment: .topLeading) {
                                if content.isEmpty {
                                    Text("Write what is true.")
                                        .foregroundStyle(SteadyTheme.mutedText)
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                }
                            }
                    }

                    chipPicker("Mood", selection: $mood, options: moods)
                    chipPicker("Trigger", selection: $trigger, options: triggers)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Tags")
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.primaryText)
                            TextField("sleep, urge, win", text: $tags)
                                .foregroundStyle(SteadyTheme.primaryText)
                                .padding(12)
                                .background(SteadyTheme.elevatedCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }

                    SteadyButton("Save entry") {
                        save()
                    }
                    .disabled(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
                }
                .padding(20)
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(SteadyTheme.secondaryText)
                }
            }
            .steadyScreenBackground()
        }
    }

    private func chipPicker(_ title: String, selection: Binding<String>, options: [String]) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 105), spacing: 10)], spacing: 10) {
                    ForEach(options, id: \.self) { option in
                        SelectableChip(title: option, isSelected: selection.wrappedValue == option, systemImage: nil) {
                            selection.wrappedValue = option
                        }
                    }
                }
            }
        }
    }

    private func save() {
        let tagList = tags
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        modelContext.insert(
            JournalEntry(
                date: .now,
                title: selectedPrompt,
                content: content,
                mood: mood,
                trigger: trigger,
                tags: tagList
            )
        )
        try? modelContext.save()
        Haptics.success()
        dismiss()
    }
}

struct JournalEntryDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var entry: JournalEntry
    @State private var tags = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                SectionHeader("Edit Entry", subtitle: entry.date.formattedShortDate())

                TextField("Title", text: $entry.title)
                    .textFieldStyle(.plain)
                    .foregroundStyle(SteadyTheme.primaryText)
                    .padding(14)
                    .background(SteadyTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                GlassCard {
                    TextEditor(text: $entry.content)
                        .frame(minHeight: 220)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(SteadyTheme.primaryText)
                }

                detailField("Mood", text: $entry.mood)
                detailField("Trigger", text: $entry.trigger)
                detailField("Tags", text: $tags)

                SteadyButton("Save changes") {
                    entry.tagList = tags
                        .split(separator: ",")
                        .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                    try? modelContext.save()
                    Haptics.success()
                }

                SteadyButton("Delete entry", systemImage: "trash.fill", style: .destructive) {
                    modelContext.delete(entry)
                    try? modelContext.save()
                    dismiss()
                }
            }
            .padding(20)
        }
        .navigationTitle("Entry")
        .navigationBarTitleDisplayMode(.inline)
        .steadyScreenBackground()
        .onAppear {
            tags = entry.tagList.joined(separator: ", ")
        }
    }

    private func detailField(_ title: String, text: Binding<String>) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)
                TextField(title, text: text)
                    .textFieldStyle(.plain)
                    .foregroundStyle(SteadyTheme.primaryText)
                    .padding(12)
                    .background(SteadyTheme.elevatedCard)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}

private struct TimelineDetailView: View {
    let item: JournalTimelineItem

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                SectionHeader(item.title, subtitle: item.subtitle)
                GlassCard {
                    Text(item.preview)
                        .font(.body)
                        .foregroundStyle(SteadyTheme.primaryText)
                        .lineSpacing(4)
                }
            }
            .padding(20)
        }
        .navigationTitle(item.category)
        .navigationBarTitleDisplayMode(.inline)
        .steadyScreenBackground()
    }
}
