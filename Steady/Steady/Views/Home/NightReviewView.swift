import SwiftUI
import SwiftData

struct NightReviewStartView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var status: String?
    @State private var showRelapseFlow = false
    @State private var showDetails = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                SectionHeader("Did you stay steady today?", subtitle: "This should take less than a minute.")

                optionButton("Yes", icon: "checkmark.circle.fill", tint: SteadyTheme.success) {
                    status = "Stayed steady"
                    showDetails = true
                }

                optionButton("Almost slipped", icon: "exclamationmark.triangle.fill", tint: SteadyTheme.warning) {
                    status = "Almost slipped"
                    showDetails = true
                }

                optionButton("I relapsed", icon: "heart.slash.fill", tint: SteadyTheme.emergencyAccent) {
                    showRelapseFlow = true
                }

                Spacer()
            }
            .padding(20)
            .navigationDestination(isPresented: $showDetails) {
                NightReviewDetailsView(status: status ?? "Stayed steady") {
                    dismiss()
                }
            }
            .fullScreenCover(isPresented: $showRelapseFlow) {
                RelapseFlowView {
                    dismiss()
                }
            }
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

    private func optionButton(_ title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                    .frame(width: 44, height: 44)
                    .background(tint.opacity(0.13))
                    .clipShape(Circle())
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(SteadyTheme.mutedText)
            }
            .padding(18)
            .background(SteadyTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct NightReviewDetailsView: View {
    @Environment(\.modelContext) private var modelContext
    let status: String
    let completion: () -> Void

    @State private var difficulty = 5.0
    @State private var mood = "Calm"
    @State private var trigger = "None"
    @State private var copingAction = "Breathed"
    @State private var note = ""
    @State private var saved = false

    private let moods = ["Calm", "Anxious", "Lonely", "Angry", "Tired", "Sad", "Hopeful"]
    private let triggers = ["None", "Boredom", "Stress", "Loneliness", "Late Night", "Social Media", "Conflict", "Other"]
    private let actions = ["Breathed", "Walked", "Journaled", "Called someone", "Prayed/meditated", "Put phone away", "Slept"]

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                SectionHeader("What happened underneath?", subtitle: "Logged. This is how patterns become visible.")

                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("How hard was today?")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.primaryText)
                        Text("\(Int(difficulty))/10")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(SteadyTheme.primaryAccent)
                        Slider(value: $difficulty, in: 1...10, step: 1)
                            .tint(SteadyTheme.primaryAccent)
                    }
                }

                pickerSection("Strongest mood", selection: $mood, options: moods)
                pickerSection("Strongest trigger", selection: $trigger, options: triggers)
                pickerSection("What helped?", selection: $copingAction, options: actions)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Optional note")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.primaryText)
                        TextEditor(text: $note)
                            .frame(minHeight: 110)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(SteadyTheme.primaryText)
                            .padding(8)
                            .background(SteadyTheme.elevatedCard)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }

                if saved {
                    GlassCard {
                        Label("Logged. This is how patterns become visible.", systemImage: "checkmark.seal.fill")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.success)
                    }
                }

                SteadyButton(saved ? "Done" : "Save review") {
                    if saved {
                        completion()
                    } else {
                        saveReview()
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle("Night Review")
        .navigationBarTitleDisplayMode(.inline)
        .steadyScreenBackground()
    }

    private func pickerSection(_ title: String, selection: Binding<String>, options: [String]) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                    ForEach(options, id: \.self) { option in
                        SelectableChip(title: option, isSelected: selection.wrappedValue == option, systemImage: nil) {
                            selection.wrappedValue = option
                        }
                    }
                }
            }
        }
    }

    private func saveReview() {
        modelContext.insert(
            DailyReview(
                date: .now,
                stayedSteadyStatus: status,
                difficulty: Int(difficulty),
                mood: mood,
                trigger: trigger,
                copingAction: copingAction,
                note: note
            )
        )

        try? modelContext.save()
        Haptics.success()

        withAnimation(.snappy) {
            saved = true
        }
    }
}
