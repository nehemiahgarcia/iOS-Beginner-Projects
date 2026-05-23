import SwiftUI
import SwiftData
import Combine

struct RescueHomeView: View {
    @EnvironmentObject private var appState: AppState
    @Query private var whyReasons: [WhyReason]
    @Query private var contacts: [AccountabilityContact]
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    SectionHeader("You’re not failing.", subtitle: "You’re in an urge wave. Just stay steady for the next 10 minutes.")

                    GlassCard {
                        VStack(spacing: 20) {
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 52))
                                .foregroundStyle(SteadyTheme.primaryGradient)
                            Text("It usually passes in 10 minutes.")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(SteadyTheme.primaryText)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    SteadyButton("Start 10-minute rescue", systemImage: "timer", style: .destructive) {
                        Haptics.warning()
                        appState.showRescueFlow = true
                    }

                    NavigationLink {
                        ReadMyWhyStandaloneView()
                    } label: {
                        rescueTile("Read my why", icon: "heart.text.square.fill", tint: SteadyTheme.primaryAccent)
                    }

                    Button {
                        messageSomeone()
                    } label: {
                        rescueTile("Message someone", icon: "message.fill", tint: SteadyTheme.secondaryAccent)
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .navigationTitle("Rescue")
            .toolbar(.hidden, for: .navigationBar)
            .steadyScreenBackground()
        }
    }

    private func rescueTile(_ title: String, icon: String, tint: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background(tint.opacity(0.12))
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

    private func messageSomeone() {
        SMSComposer.open(contact: contacts.first, openURL: openURL)
    }
}

struct RescueFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Query private var whyReasons: [WhyReason]
    @Query private var copingActions: [CopingAction]
    @Query private var contacts: [AccountabilityContact]

    @State private var step = 1
    @State private var selectedMinutes = 10
    @State private var selectedTrigger = "Stress"
    @State private var selectedAction = "Drink water"
    @State private var note = ""

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                switch step {
                case 1:
                    BreathingView {
                        advance()
                    }
                case 2:
                    ReadMyWhyView(reason: whyReasons.first) {
                        advance()
                    }
                case 3:
                    UrgeTimerView(selectedMinutes: $selectedMinutes) {
                        advance()
                    } messageAction: {
                        SMSComposer.open(contact: contacts.first, openURL: openURL)
                    }
                case 4:
                    TriggerQuickLogView(selectedTrigger: $selectedTrigger) {
                        advance()
                    }
                case 5:
                    ReplacementActionView(selectedAction: $selectedAction, actions: copingActions) {
                        saveRescueLog()
                        advance()
                    }
                default:
                    RescueCompleteView {
                        saveRescueLog()
                    } returnHome: {
                        dismiss()
                    }
                }
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .frame(width: 48, height: 48)
                    .background(SteadyTheme.elevatedCard.opacity(0.95))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .padding(.top, 18)
            .padding(.leading, 18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .steadyScreenBackground()
    }

    private func advance() {
        withAnimation(.snappy) {
            step += 1
        }
    }

    private func saveRescueLog() {
        if !hasSavedCurrentRescue {
            modelContext.insert(
                UrgeLog(
                    date: .now,
                    trigger: selectedTrigger,
                    intensity: 5,
                    durationMinutes: selectedMinutes,
                    copingActionUsed: selectedAction,
                    survived: true,
                    note: note
                )
            )
            updateCopingAction()
            try? modelContext.save()
            hasSavedCurrentRescue = true
        }
    }

    @State private var hasSavedCurrentRescue = false

    private func updateCopingAction() {
        if let existing = copingActions.first(where: { $0.name == selectedAction }) {
            existing.timesUsed += 1
            existing.timesSuccessful += 1
        } else {
            modelContext.insert(CopingAction(name: selectedAction, iconName: "checkmark.circle.fill", timesUsed: 1, timesSuccessful: 1))
        }
    }
}

enum SMSComposer {
    static func open(contact: AccountabilityContact?, openURL: OpenURLAction) {
        let fallback = "Hey, I’m having a hard urge right now. Can you check on me for 10 minutes?"
        let phone = contact?.phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let message = (contact?.messageTemplate.isEmpty == false ? contact?.messageTemplate : fallback) ?? fallback
        let encoded = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let target = phone.isEmpty ? "sms:&body=\(encoded)" : "sms:\(phone)&body=\(encoded)"

        if let url = URL(string: target) {
            openURL(url)
        }
    }
}

struct BreathingView: View {
    let continueAction: () -> Void
    @State private var animate = false

    var body: some View {
        RescueStepContainer(step: 1, title: "Breathe", subtitle: "Take a slow breath. You’re safe right now.") {
            Spacer(minLength: 24)

            ZStack {
                Circle()
                    .fill(SteadyTheme.primaryAccent.opacity(0.18))
                    .frame(width: animate ? 230 : 160, height: animate ? 230 : 160)
                    .blur(radius: 12)

                Circle()
                    .stroke(SteadyTheme.primaryGradient, lineWidth: 14)
                    .frame(width: animate ? 210 : 145, height: animate ? 210 : 145)
                    .shadow(color: SteadyTheme.primaryAccent.opacity(0.6), radius: 22)

                VStack(spacing: 6) {
                    Text(animate ? "Breathe out" : "Breathe in")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(SteadyTheme.primaryText)
                    Text("4 seconds")
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.secondaryText)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 280)
            .onAppear {
                withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                    animate = true
                }
            }

            SteadyButton("I’m ready") {
                continueAction()
            }
        }
    }
}

struct ReadMyWhyView: View {
    let reason: WhyReason?
    let continueAction: () -> Void

    var body: some View {
        RescueStepContainer(step: 2, title: "Remember", subtitle: "You wrote this for this exact moment.") {
            GlassCard {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "quote.opening")
                        .font(.title2)
                        .foregroundStyle(SteadyTheme.primaryAccent)

                    Text(reason?.reasonText.isEmpty == false ? reason?.reasonText ?? "" : "I want to become someone I respect.")
                        .font(.body)
                        .foregroundStyle(SteadyTheme.primaryText)
                        .lineSpacing(5)

                    if let letter = reason?.emergencyLetter, !letter.isEmpty {
                        Divider()
                            .background(.white.opacity(0.08))
                        Text(letter)
                            .font(.subheadline)
                            .foregroundStyle(SteadyTheme.secondaryText)
                            .lineSpacing(4)
                    }
                }
            }

            SteadyButton("Next") {
                continueAction()
            }
        }
    }
}

struct UrgeTimerView: View {
    @Binding var selectedMinutes: Int
    let continueAction: () -> Void
    let messageAction: () -> Void
    @State private var remainingSeconds = 600
    @State private var timerActive = true

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let options = [2, 5, 10, 20]

    var body: some View {
        RescueStepContainer(step: 3, title: "Wait it out", subtitle: "Don’t fight your whole life. Just stay with this timer.") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), spacing: 10)], spacing: 10) {
                ForEach(options, id: \.self) { minutes in
                    SelectableChip(title: "\(minutes) min", isSelected: selectedMinutes == minutes, systemImage: nil) {
                        selectedMinutes = minutes
                        remainingSeconds = minutes * 60
                    }
                }
            }

            ZStack {
                Circle()
                    .stroke(SteadyTheme.emergencyAccent.opacity(0.25), lineWidth: 14)
                Circle()
                    .trim(from: 0, to: CGFloat(remainingSeconds) / CGFloat(max(selectedMinutes * 60, 1)))
                    .stroke(SteadyTheme.emergencyGradient, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 5) {
                    Text(formatTime(remainingSeconds))
                        .font(.system(size: 54, weight: .bold, design: .rounded))
                        .foregroundStyle(SteadyTheme.primaryText)
                    Text("Time remaining")
                        .font(.subheadline)
                        .foregroundStyle(SteadyTheme.secondaryText)
                }
            }
            .frame(width: 230, height: 230)
            .frame(maxWidth: .infinity)
            .onReceive(timer) { _ in
                guard timerActive else { return }
                if remainingSeconds > 0 {
                    remainingSeconds -= 1
                } else {
                    timerActive = false
                    Haptics.success()
                }
            }
            .onAppear {
                remainingSeconds = selectedMinutes * 60
            }

            VStack(spacing: 12) {
                SteadyButton("I need to message someone", systemImage: "message.fill", style: .secondary) {
                    messageAction()
                }

                HStack {
                    SteadyButton("+5 min", style: .secondary) {
                        selectedMinutes += 5
                        remainingSeconds += 300
                    }
                    SteadyButton("I’m okay now", style: .destructive) {
                        continueAction()
                    }
                }
            }
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

struct TriggerQuickLogView: View {
    @Binding var selectedTrigger: String
    let continueAction: () -> Void

    private let triggers = [
        "Boredom",
        "Stress",
        "Loneliness",
        "Anger",
        "Anxiety",
        "Tiredness",
        "Social Media",
        "Late Night",
        "Conflict",
        "Other"
    ]

    var body: some View {
        RescueStepContainer(step: 4, title: "Name it", subtitle: "What caused this urge?") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 10)], spacing: 10) {
                ForEach(triggers, id: \.self) { trigger in
                    SelectableChip(title: trigger, isSelected: selectedTrigger == trigger, systemImage: icon(for: trigger)) {
                        selectedTrigger = trigger
                    }
                }
            }

            SteadyButton("Next") {
                continueAction()
            }
        }
    }

    private func icon(for trigger: String) -> String {
        switch trigger {
        case "Boredom":
            return "circle.dotted"
        case "Stress":
            return "bolt.fill"
        case "Loneliness":
            return "person.crop.circle.badge.questionmark"
        case "Late Night":
            return "moon.fill"
        case "Conflict":
            return "bubble.left.and.bubble.right.fill"
        default:
            return "waveform.path.ecg"
        }
    }
}

struct ReplacementActionView: View {
    @Binding var selectedAction: String
    let actions: [CopingAction]
    let continueAction: () -> Void

    private var availableActions: [(String, String)] {
        let defaults = [
            ("Drink water", "drop.fill"),
            ("Walk for 5 minutes", "figure.walk"),
            ("Pushups", "figure.strengthtraining.traditional"),
            ("Cold shower", "shower.fill"),
            ("Journal", "book.closed.fill"),
            ("Call someone", "phone.fill"),
            ("Put phone away", "iphone.slash"),
            ("Breathe", "lungs.fill"),
            ("Pray/meditate", "sparkles"),
            ("Clean room", "sparkle.magnifyingglass")
        ]

        if actions.isEmpty {
            return defaults
        }

        return actions.map { ($0.name, $0.iconName) }
    }

    var body: some View {
        RescueStepContainer(step: 5, title: "Take action", subtitle: "Choose one action that helps you reset.") {
            VStack(spacing: 10) {
                ForEach(availableActions, id: \.0) { action in
                    Button {
                        selectedAction = action.0
                        Haptics.light()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: action.1)
                                .foregroundStyle(SteadyTheme.secondaryAccent)
                                .frame(width: 32)
                            Text(action.0)
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.primaryText)
                            Spacer()
                            Image(systemName: selectedAction == action.0 ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selectedAction == action.0 ? SteadyTheme.success : SteadyTheme.mutedText)
                        }
                        .padding(16)
                        .background(SteadyTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            SteadyButton("I’m good for now", style: .destructive) {
                continueAction()
            }
        }
    }
}

struct RescueCompleteView: View {
    let logAction: () -> Void
    let returnHome: () -> Void
    @State private var didLog = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 86))
                .foregroundStyle(SteadyTheme.success)

            VStack(spacing: 10) {
                Text("You survived this urge.")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                    .multilineTextAlignment(.center)
                Text("That matters. Log what helped while it is still fresh.")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            VStack(spacing: 12) {
                SteadyButton(didLog ? "Logged" : "Log it", systemImage: "checkmark.circle.fill", style: .calm) {
                    logAction()
                    didLog = true
                    Haptics.success()
                }

                SteadyButton("Return home", style: .secondary) {
                    returnHome()
                }
            }
        }
        .padding(24)
        .steadyScreenBackground()
    }
}

struct ReadMyWhyStandaloneView: View {
    @Query private var reasons: [WhyReason]

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                SectionHeader("My Why", subtitle: "You wrote this for this exact moment.")
                GlassCard {
                    Text(reasons.first?.reasonText.isEmpty == false ? reasons.first?.reasonText ?? "" : "I want to become someone I respect.")
                        .font(.body)
                        .foregroundStyle(SteadyTheme.primaryText)
                        .lineSpacing(5)
                }

                if let letter = reasons.first?.emergencyLetter, !letter.isEmpty {
                    GlassCard {
                        Text(letter)
                            .font(.body)
                            .foregroundStyle(SteadyTheme.secondaryText)
                            .lineSpacing(5)
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle("My Why")
        .navigationBarTitleDisplayMode(.inline)
        .steadyScreenBackground()
    }
}
