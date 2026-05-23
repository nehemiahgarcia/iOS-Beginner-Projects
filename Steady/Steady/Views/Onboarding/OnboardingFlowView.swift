import SwiftUI
import SwiftData

struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var profile: UserProfile

    @State private var step = 0
    @State private var selectedHabit = "Vaping"
    @State private var customHabit = ""
    @State private var startDate = Date()
    @State private var goalType = "Quit completely"
    @State private var costPerDay = ""
    @State private var minutesPerDay = ""
    @State private var reasonText = ""
    @State private var emergencyLetter = ""
    @State private var dangerWindows: Set<String> = []
    @State private var morningTime = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: .now) ?? .now
    @State private var nightTime = Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: .now) ?? .now
    @State private var dangerTime = Calendar.current.date(bySettingHour: 22, minute: 45, second: 0, of: .now) ?? .now
    @State private var notificationPermissionText = ""
    @State private var privacyService = PrivacyService()

    private let habitOptions: [(String, String)] = [
        ("Porn", "eye.slash.fill"),
        ("Vaping", "wind"),
        ("Smoking", "smoke.fill"),
        ("Alcohol", "wineglass.fill"),
        ("Social Media", "iphone"),
        ("Gambling", "dice.fill"),
        ("Sugar", "birthday.cake.fill"),
        ("Procrastination", "clock.badge.exclamationmark"),
        ("Anger", "flame.fill"),
        ("Toxic Relationship", "heart.slash.fill"),
        ("Spiritual Discipline", "sparkles"),
        ("Gym Consistency", "figure.strengthtraining.traditional"),
        ("Self-harm recovery support", "cross.case.fill"),
        ("Other", "square.grid.2x2.fill")
    ]

    private let goalOptions = [
        "Quit completely",
        "Reduce gradually",
        "Avoid relapse",
        "Build discipline",
        "Track urges only"
    ]

    private let dangerOptions = [
        "Morning",
        "Afternoon",
        "Evening",
        "Late Night",
        "After Work/School",
        "When Alone",
        "When Stressed"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if step > 0 {
                    header
                }

                stepView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .steadyScreenBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.snappy) {
                    step = max(step - 1, 0)
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .frame(width: 40, height: 40)
                    .background(SteadyTheme.card)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            GeometryReader { proxy in
                RoundedRectangle(cornerRadius: 5)
                    .fill(.white.opacity(0.08))
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(SteadyTheme.primaryGradient)
                            .frame(width: proxy.size.width * CGFloat(step) / 8)
                    }
            }
            .frame(height: 7)

            Text("\(step)/8")
                .font(.caption.weight(.bold))
                .foregroundStyle(SteadyTheme.mutedText)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    @ViewBuilder
    private var stepView: some View {
        switch step {
        case 0:
            welcomeView
        case 1:
            chooseHabitView
        case 2:
            startDateView
        case 3:
            goalTypeView
        case 4:
            costTimeView
        case 5:
            whyStartedView
        case 6:
            dangerTimeView
        case 7:
            reminderSetupView
        default:
            privacySetupView
        }
    }

    private var welcomeView: some View {
        VStack(spacing: 26) {
            Spacer()

            ZStack {
                Circle()
                    .fill(SteadyTheme.primaryAccent.opacity(0.22))
                    .frame(width: 130, height: 130)
                    .blur(radius: 24)

                Text("S")
                    .font(.system(size: 82, weight: .black, design: .rounded))
                    .foregroundStyle(SteadyTheme.primaryGradient)
            }

            VStack(spacing: 14) {
                Text("Steady")
                    .font(.system(size: 42, weight: .semibold, design: .rounded))
                    .foregroundStyle(SteadyTheme.primaryText)

                Text("Survive urges.\nTrack progress.\nBecome who you’re trying to be.")
                    .font(.title3.weight(.medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .lineSpacing(4)

                Text("Private by default. Built for one day at a time.")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(SteadyTheme.mutedText)
                    .padding(.top, 4)
            }

            GlassCard {
                Text("Steady is a private self-support and accountability tool. It is not therapy, medical care, or emergency support.")
                    .font(.footnote)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            Spacer()

            SteadyButton("Get Started") {
                withAnimation(.snappy) {
                    step = 1
                }
            }
        }
        .padding(24)
    }

    private var chooseHabitView: some View {
        ScrollView {
            VStack(spacing: 22) {
                SectionHeader("What are you becoming free from?", subtitle: "Choose the habit you want Steady to help you track.")

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 12)], spacing: 12) {
                    ForEach(habitOptions, id: \.0) { option in
                        HabitOptionCard(title: option.0, icon: option.1, isSelected: selectedHabit == option.0) {
                            selectedHabit = option.0
                        }
                    }
                }

                if selectedHabit == "Other" {
                    TextField("Custom habit name", text: $customHabit)
                        .textFieldStyle(.plain)
                        .foregroundStyle(SteadyTheme.primaryText)
                        .padding(16)
                        .background(SteadyTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                if selectedHabit == "Self-harm recovery support" {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Safety note", systemImage: "exclamationmark.triangle.fill")
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.warning)
                            Text("If you might hurt yourself or someone else, contact local emergency services or a trusted person now.")
                                .font(.subheadline)
                                .foregroundStyle(SteadyTheme.secondaryText)
                        }
                    }
                }

                SteadyButton("Next") {
                    advance()
                }
            }
            .padding(20)
        }
    }

    private var startDateView: some View {
        ScrollView {
            VStack(spacing: 22) {
                SectionHeader("When did your streak begin?", subtitle: "Store the exact start date so progress feels honest.")

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                    SteadyButton("Today", style: .secondary) {
                        startDate = .now
                    }
                    SteadyButton("Yesterday", style: .secondary) {
                        startDate = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
                    }
                    SteadyButton("Pick Date", style: .secondary) {}
                }

                GlassCard {
                    DatePicker("Start date and time", selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.graphical)
                        .tint(SteadyTheme.primaryAccent)
                        .foregroundStyle(SteadyTheme.primaryText)
                }

                SteadyButton("Next") {
                    advance()
                }
            }
            .padding(20)
        }
    }

    private var goalTypeView: some View {
        ScrollView {
            VStack(spacing: 18) {
                SectionHeader("What is your goal?", subtitle: "Steady adapts around your plan without making medical claims.")

                ForEach(goalOptions, id: \.self) { option in
                    Button {
                        goalType = option
                        Haptics.light()
                    } label: {
                        HStack {
                            Text(option)
                                .font(.headline)
                            Spacer()
                            Image(systemName: goalType == option ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(goalType == option ? SteadyTheme.primaryAccent : SteadyTheme.mutedText)
                        }
                        .foregroundStyle(SteadyTheme.primaryText)
                        .padding(18)
                        .background(SteadyTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                SteadyButton("Next") {
                    advance()
                }
                .padding(.top, 10)
            }
            .padding(20)
        }
    }

    private var costTimeView: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader("What was this costing you?", subtitle: "Skip if numbers do not fit your habit.")

                GlassCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("How much did this habit cost you per day?")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.primaryText)
                        TextField("0", text: $costPerDay)
                            .keyboardType(.decimalPad)
                            .font(.title.weight(.bold))
                            .foregroundStyle(SteadyTheme.primaryText)
                            .padding(14)
                            .background(SteadyTheme.elevatedCard)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("How much time did it take per day?")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.primaryText)
                        TextField("Minutes", text: $minutesPerDay)
                            .keyboardType(.numberPad)
                            .font(.title.weight(.bold))
                            .foregroundStyle(SteadyTheme.primaryText)
                            .padding(14)
                            .background(SteadyTheme.elevatedCard)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }

                HStack {
                    SteadyButton("Skip", style: .secondary) {
                        costPerDay = ""
                        minutesPerDay = ""
                        advance()
                    }
                    SteadyButton("Next") {
                        advance()
                    }
                }
            }
            .padding(20)
        }
    }

    private var whyStartedView: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader("Why does this matter to you?", subtitle: "When the urge gets loud, we’ll show you this.")

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("My reason")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.primaryText)
                        TextEditor(text: $reasonText)
                            .frame(minHeight: 150)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(SteadyTheme.primaryText)
                            .padding(8)
                            .background(SteadyTheme.elevatedCard)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Emergency letter")
                            .font(.headline)
                            .foregroundStyle(SteadyTheme.primaryText)
                        TextEditor(text: $emergencyLetter)
                            .frame(minHeight: 120)
                            .scrollContentBackground(.hidden)
                            .foregroundStyle(SteadyTheme.primaryText)
                            .padding(8)
                            .background(SteadyTheme.elevatedCard)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }

                HStack {
                    placeholderTile("Photo", icon: "photo.fill")
                    placeholderTile("Voice note", icon: "waveform")
                }

                SteadyButton("Next") {
                    advance()
                }
            }
            .padding(20)
        }
    }

    private var dangerTimeView: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader("When are urges most likely?", subtitle: "Choose anything that feels true right now.")

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                    ForEach(dangerOptions, id: \.self) { option in
                        SelectableChip(title: option, isSelected: dangerWindows.contains(option), systemImage: iconForDanger(option)) {
                            if dangerWindows.contains(option) {
                                dangerWindows.remove(option)
                            } else {
                                dangerWindows.insert(option)
                            }
                        }
                    }
                }

                SteadyButton("Next") {
                    advance()
                }
            }
            .padding(20)
        }
    }

    private var reminderSetupView: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader("When should Steady check in?", subtitle: "Local reminders only. Nothing leaves this device.")

                reminderRow(title: "Morning pledge", icon: "sun.max.fill", time: $morningTime)
                reminderRow(title: "Night review", icon: "moon.fill", time: $nightTime)
                reminderRow(title: "Danger-hour reminder", icon: "target", time: $dangerTime)

                if !notificationPermissionText.isEmpty {
                    Text(notificationPermissionText)
                        .font(.footnote)
                        .foregroundStyle(SteadyTheme.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                SteadyButton("Enable reminders") {
                    Task {
                        let granted = await NotificationService.shared.requestAuthorization()
                        notificationPermissionText = granted ? "Reminders are enabled." : "Notifications were not enabled. You can continue without them."
                    }
                }

                SteadyButton("Next", style: .secondary) {
                    advance()
                }
            }
            .padding(20)
        }
    }

    private var privacySetupView: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(SteadyTheme.primaryAccent.opacity(0.25))
                    .frame(width: 128, height: 128)
                    .blur(radius: 18)

                Image(systemName: "lock.fill")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(SteadyTheme.primaryGradient)
                    .frame(width: 118, height: 118)
                    .background(SteadyTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            }

            VStack(spacing: 10) {
                Text("Your entries are private.")
                    .font(.title.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                Text("Stored on your device.\nYou’re in control.")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            GlassCard {
                Text("Steady is a private self-support and accountability tool. It is not therapy, medical care, or emergency support.")
                    .font(.footnote)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            Spacer()

            VStack(spacing: 12) {
                SteadyButton("Enable Face ID", systemImage: "faceid") {
                    Task {
                        let unlocked = await privacyService.authenticate(reason: "Enable privacy lock for Steady")
                        await completeOnboarding(faceIDEnabled: unlocked)
                    }
                }

                SteadyButton("Not now", style: .secondary) {
                    Task {
                        await completeOnboarding(faceIDEnabled: false)
                    }
                }
            }
        }
        .padding(24)
    }

    private func placeholderTile(_ title: String, icon: String) -> some View {
        GlassCard(padding: 16) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(SteadyTheme.secondaryAccent)
                Text("\(title) placeholder")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func reminderRow(title: String, icon: String, time: Binding<Date>) -> some View {
        GlassCard {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(SteadyTheme.primaryAccent)
                    .frame(width: 42, height: 42)
                    .background(SteadyTheme.primaryAccent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                Spacer()

                DatePicker("", selection: time, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .tint(SteadyTheme.primaryAccent)
            }
        }
    }

    private func iconForDanger(_ title: String) -> String {
        switch title {
        case "Morning":
            return "sunrise.fill"
        case "Afternoon":
            return "sun.max.fill"
        case "Evening":
            return "sunset.fill"
        case "Late Night":
            return "moon.fill"
        case "After Work/School":
            return "briefcase.fill"
        case "When Alone":
            return "person.fill.questionmark"
        case "When Stressed":
            return "bolt.heart.fill"
        default:
            return "clock.fill"
        }
    }

    private func advance() {
        withAnimation(.snappy) {
            step = min(step + 1, 8)
        }
    }

    private func completeOnboarding(faceIDEnabled: Bool) async {
        let resolvedHabitName = selectedHabit == "Other" && !customHabit.isEmpty ? customHabit : selectedHabit
        let habit = Habit(
            name: resolvedHabitName,
            category: selectedHabit,
            startDate: startDate,
            goalType: goalType,
            costPerDay: Double(costPerDay) ?? 0,
            minutesPerDay: Int(minutesPerDay) ?? 0,
            dangerWindows: Array(dangerWindows),
            isActive: true
        )

        let why = WhyReason(
            reasonText: reasonText.isEmpty ? "I want to become someone I respect." : reasonText,
            emergencyLetter: emergencyLetter
        )

        let reminders = ReminderSettings(
            morningPledgeEnabled: true,
            morningPledgeTime: morningTime,
            nightReviewEnabled: true,
            nightReviewTime: nightTime,
            dangerHourEnabled: true,
            dangerHourTime: dangerTime
        )

        modelContext.insert(habit)
        modelContext.insert(why)
        modelContext.insert(reminders)
        modelContext.insert(AccountabilityContact())
        seedCopingActions()

        profile.hasCompletedOnboarding = true
        profile.faceIDEnabled = faceIDEnabled
        try? modelContext.save()

        await NotificationService.shared.schedule(settings: reminders, hidePreviews: profile.hideNotificationPreviews)
    }

    private func seedCopingActions() {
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

        for action in defaults {
            modelContext.insert(CopingAction(name: action.0, iconName: action.1))
        }
    }
}
