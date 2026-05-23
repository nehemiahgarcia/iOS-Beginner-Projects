import SwiftUI

struct AgapeButton: View {
    var title: String
    var systemImage: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            buttonLabel
        }
        .buttonStyle(.plain)
        .foregroundStyle(AgapeColor.warmCream)
    }

    @ViewBuilder
    private var buttonLabel: some View {
        if let systemImage {
            Label(title, systemImage: systemImage)
                .font(.agapeCaption(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: AgapeSpacing.radius, style: .continuous)
                        .stroke(AgapeColor.mutedGold.opacity(0.55), lineWidth: 1)
                )
        } else {
            Text(title)
                .font(.agapeCaption(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: AgapeSpacing.radius, style: .continuous)
                        .stroke(AgapeColor.mutedGold.opacity(0.55), lineWidth: 1)
                )
        }
    }
}

struct GoldButton: View {
    var title: String
    var systemImage: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            buttonLabel
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var buttonLabel: some View {
        if let systemImage {
            Label(title, systemImage: systemImage)
                .font(.agapeCaption(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(goldFill)
                .foregroundStyle(AgapeColor.background)
        } else {
            Text(title)
                .font(.agapeCaption(14))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(goldFill)
                .foregroundStyle(AgapeColor.background)
        }
    }

    private var goldFill: some View {
        RoundedRectangle(cornerRadius: AgapeSpacing.radius, style: .continuous)
            .fill(LinearGradient(
                colors: [AgapeColor.softGold, AgapeColor.mutedGold],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
    }
}

struct QuietCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content.quietCardStyle()
    }
}

struct ScriptureCard: View {
    var verse: BibleVerse
    var action: (() -> Void)?

    var body: some View {
        Button {
            action?()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text(verse.reference)
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedGold)
                Text(verse.text)
                    .font(.system(size: 17, design: .serif))
                    .lineSpacing(7)
                    .multilineTextAlignment(.leading)
                HStack {
                    Text(verse.translation)
                        .font(.agapeCaption(11))
                        .foregroundStyle(AgapeColor.mutedText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(AgapeColor.mutedGold)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .quietCardStyle()
        }
        .buttonStyle(.plain)
    }
}

struct VerseRow: View {
    var verse: BibleVerse
    var isHighlighted: Bool = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(verse.verseNumber)")
                .font(.agapeCaption(11))
                .foregroundStyle(AgapeColor.mutedGold)
                .frame(width: 24, alignment: .trailing)
            Text(verse.text)
                .font(.system(size: 20, design: .serif))
                .lineSpacing(9)
                .foregroundStyle(AgapeColor.warmCream)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isHighlighted ? AgapeColor.mutedGold.opacity(0.16) : .clear)
                )
        }
        .contentShape(Rectangle())
    }
}

struct BookRow: View {
    var book: BibleBook

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(book.name)
                    .font(.agapeBody(16))
                Text(book.testament)
                    .font(.agapeCaption(11))
                    .foregroundStyle(AgapeColor.mutedText)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(AgapeColor.mutedGold)
        }
        .padding(.vertical, 10)
    }
}

struct ChapterGrid: View {
    var chapters: [BibleChapter]
    var selectedChapterId: String?
    var action: (BibleChapter) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(chapters) { chapter in
                Button {
                    action(chapter)
                } label: {
                    Text("\(chapter.number)")
                        .font(.agapeCaption(14))
                        .frame(width: 46, height: 42)
                        .background(
                            RoundedRectangle(cornerRadius: AgapeSpacing.radius)
                                .fill(selectedChapterId == chapter.id ? AgapeColor.mutedGold : AgapeColor.surface)
                        )
                        .foregroundStyle(selectedChapterId == chapter.id ? AgapeColor.background : AgapeColor.warmCream)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct ReflectionCard: View {
    var title: String
    var subtitle: String
    var mood: String

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(mood.capitalized)
                    .font(.agapeCaption(11))
                    .foregroundStyle(AgapeColor.mutedGold)
                Spacer()
                Image(systemName: "circle")
                    .font(.system(size: 8))
                    .foregroundStyle(AgapeColor.mutedGold.opacity(0.7))
            }
            Text(title)
                .font(.agapeTitle(22))
            Text(subtitle)
                .font(.agapeBody(13))
                .foregroundStyle(AgapeColor.mutedText)
                .lineLimit(2)
        }
        .quietCardStyle()
    }
}

struct MoodChip: View {
    var title: String
    var isSelected: Bool = false
    var action: (() -> Void)?

    var body: some View {
        Button {
            action?()
        } label: {
            Text(title.capitalized)
                .font(.agapeCaption(12))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? AgapeColor.mutedGold : AgapeColor.surface)
                )
                .foregroundStyle(isSelected ? AgapeColor.background : AgapeColor.warmCream)
        }
        .buttonStyle(.plain)
    }
}

struct CollectionCard: View {
    var name: String
    var count: Int

    var body: some View {
        HStack {
            Image(systemName: "folder")
                .foregroundStyle(AgapeColor.mutedGold)
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.agapeBody(16))
                Text("\(count) passages")
                    .font(.agapeCaption(11))
                    .foregroundStyle(AgapeColor.mutedText)
            }
            Spacer()
        }
        .quietCardStyle()
    }
}

struct PreferenceRow<Control: View>: View {
    var title: String
    var subtitle: String?
    @ViewBuilder var control: Control

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.agapeBody(15))
                if let subtitle {
                    Text(subtitle)
                        .font(.agapeCaption(11))
                        .foregroundStyle(AgapeColor.mutedText)
                }
            }
            Spacer()
            control
        }
        .padding(.vertical, 10)
    }
}

struct ReadingToolbar: View {
    var onSave: () -> Void
    var onPreferences: () -> Void
    var onQuiet: () -> Void

    var body: some View {
        HStack {
            Button(action: onSave) { Image(systemName: "bookmark") }
            Spacer()
            Button(action: onPreferences) { Image(systemName: "textformat.size") }
            Spacer()
            Button(action: onQuiet) { Image(systemName: "moon.stars") }
        }
        .font(.system(size: 18))
        .foregroundStyle(AgapeColor.mutedGold)
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: Capsule())
    }
}
