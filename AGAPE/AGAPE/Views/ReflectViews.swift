import PencilKit
import SwiftData
import SwiftUI

struct ReflectionHubView: View {
    @Query(sort: \ReflectionEntry.createdAt, order: .reverse) private var reflections: [ReflectionEntry]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(title: "Reflect", subtitle: "Timeline-based reflection without pressure.")
                NavigationLink(destination: JournalEntryView()) {
                    GoldButton(title: "New Reflection", systemImage: "plus") {}
                }
                .buttonStyle(.plain)

                HStack {
                    NavigationLink(destination: DailyReflectionView()) {
                        smallAction("Daily", icon: "sun.max")
                    }
                    NavigationLink(destination: HandwrittenNotesView()) {
                        smallAction("Handwrite", icon: "pencil.tip")
                    }
                    NavigationLink(destination: MoodPickerView(selectedMood: .constant("peaceful"))) {
                        smallAction("Mood", icon: "face.smiling")
                    }
                }

                if reflections.isEmpty {
                    ReflectionCard(title: "God's peace is still present.", subtitle: "Philippians 4:6-7", mood: "Anxiety")
                } else {
                    ForEach(reflections) { entry in
                        NavigationLink(destination: ReflectionDetailView(entry: entry)) {
                            ReflectionCard(title: entry.title, subtitle: entry.content, mood: entry.mood)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Reflect")
        .agapeScreen()
    }

    private func smallAction(_ title: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
                .font(.agapeCaption(11))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))
        .foregroundStyle(AgapeColor.mutedGold)
    }
}

struct JournalEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var content = ""
    @State private var mood = "peaceful"
    @State private var tags = ""
    @State private var showMoodPicker = false
    @State private var attachVerse = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                TextField("Title", text: $title)
                    .font(.agapeTitle(26))
                    .padding()
                    .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))

                TextEditor(text: $content)
                    .font(.agapeBody(16))
                    .lineSpacing(6)
                    .frame(minHeight: 220)
                    .padding(10)
                    .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(alignment: .topLeading) {
                        if content.isEmpty {
                            Text("Write what your heart is carrying.")
                                .font(.agapeBody(16))
                                .foregroundStyle(AgapeColor.mutedText)
                                .padding(18)
                        }
                    }

                Button {
                    showMoodPicker = true
                } label: {
                    PreferenceRow(title: "Mood", subtitle: mood.capitalized) {
                        Image(systemName: "chevron.right")
                    }
                    .quietCardStyle()
                }
                .buttonStyle(.plain)

                TextField("Emotional tags", text: $tags)
                    .padding()
                    .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))

                Toggle("Attach Philippians 4:7", isOn: $attachVerse)
                    .quietCardStyle()

                GoldButton(title: "Save Reflection", systemImage: "checkmark") {
                    let service = LocalReflectionService(context: modelContext)
                    let verse = attachVerse ? BibleVerse(
                        id: "PHP.4.2",
                        bibleId: "mock-agape",
                        chapterId: "PHP.4",
                        reference: "Philippians 4:7",
                        text: "The peace of God can stand guard where fear has been loud.",
                        verseNumber: 2,
                        translation: "AGAPE"
                    ) : nil
                    try? service.saveReflection(
                        title: title,
                        content: content,
                        mood: mood,
                        tags: tags.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) },
                        attachedVerse: verse
                    )
                    dismiss()
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("New Reflection")
        .sheet(isPresented: $showMoodPicker) {
            MoodPickerView(selectedMood: $mood)
                .presentationDetents([.medium])
        }
        .agapeScreen()
    }
}

struct MoodPickerView: View {
    @Binding var selectedMood: String
    private let moods = ["peaceful", "hopeful", "anxious", "grateful", "comforted", "tired", "uncertain", "heavy"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeader(title: "How are you feeling?", subtitle: "Choose what feels honest.")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 12)], spacing: 12) {
                    ForEach(moods, id: \.self) { mood in
                        MoodChip(title: mood, isSelected: mood == selectedMood) {
                            selectedMood = mood
                        }
                    }
                }
                TextField("How can we pray for you?", text: .constant(""))
                    .padding()
                    .background(AgapeColor.surface, in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Mood")
        .agapeScreen()
    }
}

struct ReflectionDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var entry: ReflectionEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(entry.createdAt.formatted(date: .long, time: .omitted))
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedGold)
                Text(entry.title)
                    .font(.agapeTitle(32))
                Text(entry.content)
                    .font(.agapeBody(17))
                    .lineSpacing(7)
                if let reference = entry.attachedVerseReference, let text = entry.attachedVerseText {
                    QuietCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(reference)
                                .font(.agapeCaption())
                                .foregroundStyle(AgapeColor.mutedGold)
                            Text(text)
                                .font(.system(size: 18, design: .serif))
                                .lineSpacing(7)
                        }
                    }
                }
                HStack {
                    MoodChip(title: entry.mood, isSelected: true)
                    ForEach(entry.tags, id: \.self) { tag in MoodChip(title: tag) }
                }
                AgapeButton(title: "Delete Reflection", systemImage: "trash") {
                    modelContext.delete(entry)
                    try? modelContext.save()
                    dismiss()
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Reflection")
        .agapeScreen()
    }
}

struct HandwrittenNotesView: View {
    @State private var canvasView = PKCanvasView()

    var body: some View {
        VStack(spacing: 18) {
            SectionHeader(title: "Handwritten Notes", subtitle: "Write freely, sketch softly, save later.")
                .padding(.horizontal, AgapeSpacing.page)
            PencilCanvasView(canvasView: $canvasView)
                .background(AgapeColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.horizontal, AgapeSpacing.page)
            GoldButton(title: "Save Drawing", systemImage: "checkmark") {}
                .padding(.horizontal, AgapeSpacing.page)
        }
        .padding(.vertical, AgapeSpacing.page)
        .navigationTitle("Handwritten Notes")
        .agapeScreen()
    }
}

struct PencilCanvasView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = UIColor(AgapeColor.surface)
        canvasView.tool = PKInkingTool(.pen, color: UIColor(AgapeColor.softGold), width: 3)
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

struct DailyReflectionView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(title: "Today's Encouragement", subtitle: "Psalm 34:18")
                QuietCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("God is near to the brokenhearted.")
                            .font(.agapeTitle(28))
                        Text("You may want to read Psalm 34 slowly today. Let the nearness of God be received as comfort, not a task.")
                            .font(.agapeBody(16))
                            .lineSpacing(6)
                    }
                }
                GoldButton(title: "Reflect on this", systemImage: "square.and.pencil") {}
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Daily Reflection")
        .agapeScreen()
    }
}

