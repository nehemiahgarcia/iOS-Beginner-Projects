import SwiftUI
import SwiftData

struct RelapseFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Habit> { $0.isActive }) private var habits: [Habit]

    let onComplete: (() -> Void)?

    init(onComplete: (() -> Void)? = nil) {
        self.onComplete = onComplete
    }

    @State private var step = 0
    @State private var relapseType = "I almost relapsed"
    @State private var whatHappened = ""
    @State private var location = ""
    @State private var emotion = "Stress"
    @State private var trigger = "Late Night"
    @State private var whatCouldHelp = ""
    @State private var resetChoice = "Mark as slip"

    private let relapseTypes = [
        "I had an urge but resisted",
        "I almost relapsed",
        "I slipped briefly",
        "I fully relapsed"
    ]

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case 0:
                    slipRelapseView
                case 1:
                    autopsyView
                case 2:
                    resetDecisionView
                default:
                    compassionView
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(SteadyTheme.secondaryText)
                    }
                }
            }
        }
    }

    private var slipRelapseView: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader("What happened?", subtitle: "No shame language here. Just honesty.")

                ForEach(relapseTypes, id: \.self) { type in
                    Button {
                        relapseType = type
                        Haptics.light()
                    } label: {
                        HStack {
                            Text(type)
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.primaryText)
                            Spacer()
                            Image(systemName: relapseType == type ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(relapseType == type ? SteadyTheme.primaryAccent : SteadyTheme.mutedText)
                        }
                        .padding(18)
                        .background(SteadyTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                SteadyButton("Next") {
                    advance()
                }
            }
            .padding(20)
        }
        .steadyScreenBackground()
    }

    private var autopsyView: some View {
        ScrollView {
            VStack(spacing: 18) {
                SectionHeader("Let’s understand it.", subtitle: "This is data, not failure.")

                textArea("What happened before it?", text: $whatHappened, height: 110)
                textField("Where were you?", text: $location)
                picker("What emotion was strongest?", selection: $emotion, options: ["Stress", "Loneliness", "Anger", "Anxiety", "Tiredness", "Sadness", "Boredom"])
                picker("What trigger?", selection: $trigger, options: ["Late Night", "Boredom", "Stress", "Social Media", "Conflict", "When Alone", "Other"])
                textArea("What could help next time?", text: $whatCouldHelp, height: 110)

                SteadyButton("Next") {
                    advance()
                }
            }
            .padding(20)
        }
        .steadyScreenBackground()
    }

    private var resetDecisionView: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader("How should we log this?", subtitle: "Choose the option that best matches what happened.")

                ForEach(["Keep streak, mark as urge resisted", "Mark as slip", "Reset streak"], id: \.self) { choice in
                    Button {
                        resetChoice = choice
                        Haptics.light()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(choice)
                                    .font(.headline)
                                    .foregroundStyle(SteadyTheme.primaryText)
                                if choice == "Reset streak" {
                                    Text("Use this when the streak truly restarted.")
                                        .font(.caption)
                                        .foregroundStyle(SteadyTheme.secondaryText)
                                }
                            }
                            Spacer()
                            Image(systemName: resetChoice == choice ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(resetChoice == choice ? SteadyTheme.primaryAccent : SteadyTheme.mutedText)
                        }
                        .padding(18)
                        .background(SteadyTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                SteadyButton("Save") {
                    save()
                    advance()
                }
            }
            .padding(20)
        }
        .steadyScreenBackground()
    }

    private var compassionView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "heart.circle.fill")
                .font(.system(size: 84))
                .foregroundStyle(SteadyTheme.primaryGradient)

            VStack(spacing: 12) {
                Text("You are not starting from zero.")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                    .multilineTextAlignment(.center)

                Text("You are starting with more information.")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            SteadyButton("Return home") {
                onComplete?()
                dismiss()
            }
        }
        .padding(24)
        .steadyScreenBackground()
    }

    private func textField(_ title: String, text: Binding<String>) -> some View {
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

    private func textArea(_ title: String, text: Binding<String>, height: CGFloat) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)
                TextEditor(text: text)
                    .frame(minHeight: height)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(SteadyTheme.primaryText)
                    .padding(8)
                    .background(SteadyTheme.elevatedCard)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private func picker(_ title: String, selection: Binding<String>, options: [String]) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 115), spacing: 10)], spacing: 10) {
                    ForEach(options, id: \.self) { option in
                        SelectableChip(title: option, isSelected: selection.wrappedValue == option, systemImage: nil) {
                            selection.wrappedValue = option
                        }
                    }
                }
            }
        }
    }

    private func advance() {
        withAnimation(.snappy) {
            step += 1
        }
    }

    private func save() {
        let shouldReset = resetChoice == "Reset streak"
        modelContext.insert(
            RelapseLog(
                date: .now,
                relapseType: relapseType,
                trigger: trigger,
                emotion: emotion,
                location: location,
                whatHappened: whatHappened,
                whatCouldHelpNextTime: whatCouldHelp,
                resetStreak: shouldReset
            )
        )

        if shouldReset {
            habits.first?.startDate = .now
        }

        try? modelContext.save()
        Haptics.success()
    }
}
