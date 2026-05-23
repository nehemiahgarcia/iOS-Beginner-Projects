import SwiftUI
import SwiftData
import UIKit

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \UserProfile.createdAt) private var profiles: [UserProfile]
    @Query(filter: #Predicate<Habit> { $0.isActive }) private var habits: [Habit]
    @Query private var reasons: [WhyReason]
    @Query private var reminders: [ReminderSettings]
    @Query private var contacts: [AccountabilityContact]
    @Query private var pledges: [Pledge]
    @Query private var reviews: [DailyReview]
    @Query private var urges: [UrgeLog]
    @Query private var relapses: [RelapseLog]
    @Query private var journals: [JournalEntry]
    @Query private var actions: [CopingAction]

    @StateObject private var privacyService = PrivacyService()
    @State private var statusMessage = ""
    @State private var showDeleteConfirmation = false
    @State private var activeSheet: SettingsSheet?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    header

                    if let profile = profiles.first {
                        profileSettings(profile: profile)
                    }

                    planGroup
                    whyGroup
                    supportGroup
                    privacyGroup
                    appGroup
                }
                .padding(20)
                .padding(.bottom, 80)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $activeSheet) { sheet in
                sheetContent(sheet)
            }
            .alert("Delete all Steady data?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    deleteData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes local habit, journal, urge, review, and settings data from this device.")
            }
            .steadyScreenBackground()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Settings")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(SteadyTheme.primaryText)
            Text("Your data stays on this device in v1.")
                .font(.subheadline)
                .foregroundStyle(SteadyTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func profileSettings(profile: UserProfile) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Safety positioning")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                Text("Steady is a private self-support and accountability tool. It is not therapy, medical care, or emergency support.")
                    .font(.footnote)
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .lineSpacing(3)

                if habits.first?.category == "Self-harm recovery support" {
                    Text("If you might hurt yourself or someone else, contact local emergency services or a trusted person now.")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(SteadyTheme.warning)
                }
            }
        }
    }

    private var planGroup: some View {
        settingsGroup("My Plan") {
            settingsButton(icon: "target", title: "Habit", value: habits.first?.name ?? "Not set") {
                open(.plan)
            }
            settingsButton(icon: "calendar", title: "Start date", value: habits.first?.startDate.formattedShortDate() ?? "Not set", tint: SteadyTheme.secondaryAccent) {
                open(.plan)
            }
            settingsButton(icon: "flag.fill", title: "Goal type", value: habits.first?.goalType ?? "Not set", tint: SteadyTheme.warning) {
                open(.plan)
            }
            if HabitDisplayRules.tracksMoney(habits.first) || HabitDisplayRules.tracksTimeReclaimed(habits.first) {
                settingsButton(icon: "clock.fill", title: "Cost/time settings", value: costTimeValue, tint: SteadyTheme.success) {
                    open(.plan)
                }
            }
        }
    }

    private var whyGroup: some View {
        settingsGroup("My Why") {
            settingsButton(icon: "heart.text.square.fill", title: "Reason", value: reasons.first?.reasonText.isEmpty == false ? "Saved" : "Not set") {
                open(.why)
            }
            settingsButton(icon: "photo.fill", title: "Photo note/path", value: reasons.first?.photoPath?.isEmpty == false ? "Saved" : "Optional", tint: SteadyTheme.secondaryAccent) {
                open(.why)
            }
            settingsButton(icon: "waveform", title: "Voice note/path", value: reasons.first?.voiceNotePath?.isEmpty == false ? "Saved" : "Optional", tint: SteadyTheme.secondaryAccent) {
                open(.why)
            }
            settingsButton(icon: "envelope.open.fill", title: "Emergency letter", value: reasons.first?.emergencyLetter.isEmpty == false ? "Saved" : "Optional", tint: SteadyTheme.primaryAccent) {
                open(.why)
            }
        }
    }

    private var supportGroup: some View {
        settingsGroup("Support") {
            settingsButton(icon: "person.crop.circle.badge.checkmark", title: "Accountability contact", value: contacts.first?.name.isEmpty == false ? contacts.first?.name : "Add", tint: SteadyTheme.secondaryAccent) {
                open(.support)
            }
            settingsButton(icon: "message.fill", title: "Panic message template", value: "Editable", tint: SteadyTheme.warning) {
                open(.support)
            }
            settingsButton(icon: "cross.case.fill", title: "Crisis resources", value: "View", tint: SteadyTheme.emergencyAccent) {
                open(.crisis)
            }
        }
    }

    private var privacyGroup: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Privacy")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                if let profile = profiles.first {
                    Toggle(isOn: Binding(
                        get: { profile.faceIDEnabled },
                        set: { enabled in
                            if enabled {
                                Task {
                                    let success = await privacyService.authenticate(reason: "Enable biometric privacy lock for Steady")
                                    profile.faceIDEnabled = success
                                    try? modelContext.save()
                                    statusMessage = success ? "Biometric privacy lock enabled." : privacyService.lastErrorMessage ?? "Biometrics were not enabled."
                                }
                            } else {
                                profile.faceIDEnabled = false
                                try? modelContext.save()
                                statusMessage = "Privacy lock disabled."
                            }
                        }
                    )) {
                        Label("Face ID / Touch ID only", systemImage: "faceid")
                    }
                    .tint(SteadyTheme.primaryAccent)

                    Toggle(isOn: Binding(
                        get: { profile.hideNotificationPreviews },
                        set: { enabled in
                            profile.hideNotificationPreviews = enabled
                            try? modelContext.save()
                            rescheduleReminders()
                        }
                    )) {
                        Label("Hide notification previews", systemImage: "eye.slash.fill")
                    }
                    .tint(SteadyTheme.primaryAccent)
                }

                Button {
                    UIPasteboard.general.string = exportText
                    statusMessage = "Local export copied."
                } label: {
                    SettingsRow(icon: "square.and.arrow.up.fill", title: "Copy data export", value: "JSON")
                }
                .buttonStyle(.plain)

                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "trash.fill")
                            .foregroundStyle(SteadyTheme.emergencyAccent)
                            .frame(width: 28, height: 28)
                            .background(SteadyTheme.emergencyAccent.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        Text("Delete data")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(SteadyTheme.primaryText)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var appGroup: some View {
        settingsGroup("App") {
            settingsButton(icon: "paintpalette.fill", title: "Theme", value: profiles.first?.selectedTheme ?? SteadyTheme.currentThemeName) {
                open(.theme)
            }
            settingsButton(icon: "bell.fill", title: "Reminders", value: "Edit", tint: SteadyTheme.warning) {
                open(.reminders)
            }
            settingsButton(icon: "rectangle.on.rectangle", title: "Widget display", value: "Configure", tint: SteadyTheme.secondaryAccent) {
                open(.widgets)
            }

            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(SteadyTheme.secondaryText)
                    .padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: SettingsSheet) -> some View {
        switch sheet {
        case .plan:
            if let habit = habits.first {
                HabitPlanEditView(habit: habit)
            }
        case .why:
            if let reason = reasons.first {
                WhyReasonEditView(reason: reason)
            }
        case .support:
            if let contact = contacts.first {
                SupportEditView(contact: contact)
            }
        case .crisis:
            CrisisResourcesView()
        case .theme:
            if let profile = profiles.first {
                ThemeSettingsView(profile: profile)
            }
        case .reminders:
            if let reminder = reminders.first {
                ReminderSettingsEditView(settings: reminder, hidePreviews: profiles.first?.hideNotificationPreviews ?? false)
            }
        case .widgets:
            WidgetSettingsView()
        }
    }

    private func settingsButton(icon: String, title: String, value: String? = nil, tint: Color = SteadyTheme.primaryAccent, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            SettingsRow(icon: icon, title: title, value: value, tint: tint)
        }
        .buttonStyle(.plain)
    }

    private func settingsGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)
                content()
            }
        }
    }

    private func open(_ sheet: SettingsSheet) {
        ensureBaseRecords()
        activeSheet = sheet
    }

    private func ensureBaseRecords() {
        if habits.first == nil {
            modelContext.insert(Habit(name: "Steady", category: "Other", startDate: .now, goalType: "Build discipline"))
        }
        if reasons.first == nil {
            modelContext.insert(WhyReason(reasonText: "I want to become someone I respect."))
        }
        if reminders.first == nil {
            modelContext.insert(ReminderSettings())
        }
        if contacts.first == nil {
            modelContext.insert(AccountabilityContact())
        }
        try? modelContext.save()
    }

    private var costTimeValue: String {
        guard let habit = habits.first else { return "Not set" }
        var parts: [String] = []
        if HabitDisplayRules.tracksMoney(habit) {
            parts.append("\(currency(habit.costPerDay))/day")
        }
        if HabitDisplayRules.tracksTimeReclaimed(habit) {
            parts.append("\(habit.minutesPerDay)m/day")
        }
        return parts.isEmpty ? "Not used" : parts.joined(separator: " • ")
    }

    private var exportText: String {
        """
        {
          "habit": "\(habits.first?.name ?? "")",
          "reviews": \(reviews.count),
          "urges": \(urges.count),
          "relapses": \(relapses.count),
          "journalEntries": \(journals.count)
        }
        """
    }

    private func currency(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0)))
    }

    private func rescheduleReminders() {
        guard let settings = reminders.first else { return }
        let hidePreviews = profiles.first?.hideNotificationPreviews ?? false
        Task {
            await NotificationService.shared.schedule(settings: settings, hidePreviews: hidePreviews)
        }
    }

    private func deleteData() {
        for item in habits { modelContext.delete(item) }
        for item in reasons { modelContext.delete(item) }
        for item in reminders { modelContext.delete(item) }
        for item in contacts { modelContext.delete(item) }
        for item in pledges { modelContext.delete(item) }
        for item in reviews { modelContext.delete(item) }
        for item in urges { modelContext.delete(item) }
        for item in relapses { modelContext.delete(item) }
        for item in journals { modelContext.delete(item) }
        for item in actions { modelContext.delete(item) }
        for profile in profiles { modelContext.delete(profile) }
        modelContext.insert(UserProfile())
        try? modelContext.save()
        statusMessage = "Local data deleted."
    }
}

private enum SettingsSheet: String, Identifiable {
    case plan
    case why
    case support
    case crisis
    case theme
    case reminders
    case widgets

    var id: String { rawValue }
}

struct HabitPlanEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var habit: Habit

    private let categories = [
        "Porn", "Vaping", "Smoking", "Alcohol", "Social Media", "Gambling", "Sugar",
        "Procrastination", "Anger", "Toxic Relationship", "Spiritual Discipline",
        "Gym Consistency", "Self-harm recovery support", "Other"
    ]
    private let goals = ["Quit completely", "Reduce gradually", "Avoid relapse", "Build discipline", "Track urges only"]

    var body: some View {
        editShell("My Plan") {
            TextField("Habit name", text: $habit.name)
                .steadyTextField()

            picker("Category", selection: $habit.category, options: categories)
            picker("Goal", selection: $habit.goalType, options: goals)

            DatePicker("Start date", selection: $habit.startDate, displayedComponents: [.date, .hourAndMinute])
                .tint(SteadyTheme.primaryAccent)
                .foregroundStyle(SteadyTheme.primaryText)
                .padding(14)
                .background(SteadyTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            if HabitDisplayRules.categorySupportsMoney(habit.category) {
                numericField("Cost per day", value: Binding(
                    get: { String(format: "%.0f", habit.costPerDay) },
                    set: { habit.costPerDay = Double($0) ?? 0 }
                ))
            }

            if HabitDisplayRules.categorySupportsTime(habit.category) {
                numericField("Minutes per day", value: Binding(
                    get: { "\(habit.minutesPerDay)" },
                    set: { habit.minutesPerDay = Int($0) ?? 0 }
                ))
            }

            if habit.category == "Self-harm recovery support" {
                Text("If you might hurt yourself or someone else, contact local emergency services or a trusted person now.")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(SteadyTheme.warning)
            }

            SteadyButton("Save") {
                if !HabitDisplayRules.categorySupportsMoney(habit.category) {
                    habit.costPerDay = 0
                }
                if !HabitDisplayRules.categorySupportsTime(habit.category) {
                    habit.minutesPerDay = 0
                }
                try? modelContext.save()
                Haptics.success()
                dismiss()
            }
        }
    }
}

struct WhyReasonEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var reason: WhyReason

    var body: some View {
        editShell("My Why") {
            textArea("Reason", text: $reason.reasonText, height: 150)
            textArea("Emergency letter", text: $reason.emergencyLetter, height: 130)
            TextField("Photo note or local path", text: optionalStringBinding($reason.photoPath))
                .steadyTextField()
            TextField("Voice note or local path", text: optionalStringBinding($reason.voiceNotePath))
                .steadyTextField()

            SteadyButton("Save") {
                reason.updatedAt = .now
                try? modelContext.save()
                Haptics.success()
                dismiss()
            }
        }
    }
}

struct SupportEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Bindable var contact: AccountabilityContact

    var body: some View {
        editShell("Support") {
            TextField("Contact name", text: $contact.name)
                .steadyTextField()
            TextField("Phone number", text: $contact.phoneNumber)
                .keyboardType(.phonePad)
                .steadyTextField()
            textArea("Panic message", text: $contact.messageTemplate, height: 120)

            SteadyButton("Test message", systemImage: "message.fill", style: .secondary) {
                SMSComposer.open(contact: contact, openURL: openURL)
            }

            SteadyButton("Save") {
                try? modelContext.save()
                Haptics.success()
                dismiss()
            }
        }
    }
}

struct CrisisResourcesView: View {
    var body: some View {
        editShell("Crisis Resources") {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("If you might hurt yourself or someone else, contact local emergency services or a trusted person now.")
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.warning)
                    Text("Steady is not emergency support. Use this screen as a quick reminder to reach a real person immediately.")
                        .font(.subheadline)
                        .foregroundStyle(SteadyTheme.secondaryText)
                }
            }
        }
    }
}

struct ThemeSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var profile: UserProfile

    var body: some View {
        editShell("Theme") {
            ForEach(SteadyTheme.availableThemes, id: \.self) { theme in
                Button {
                    profile.selectedTheme = theme
                    UserDefaults.standard.set(theme, forKey: SteadyTheme.themeNameKey)
                    try? modelContext.save()
                    Haptics.light()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(theme)
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.primaryText)
                            Text(theme == "Midnight Sanctuary" ? "Dark violet default" : "Alternate visual mode")
                                .font(.caption)
                                .foregroundStyle(SteadyTheme.secondaryText)
                        }
                        Spacer()
                        Image(systemName: profile.selectedTheme == theme ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(profile.selectedTheme == theme ? SteadyTheme.primaryAccent : SteadyTheme.mutedText)
                    }
                    .padding(16)
                    .background(SteadyTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            SteadyButton("Done") {
                dismiss()
            }
        }
    }
}

struct ReminderSettingsEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var settings: ReminderSettings
    let hidePreviews: Bool
    @State private var status = ""

    var body: some View {
        editShell("Reminders") {
            reminderToggle("Morning pledge", isOn: $settings.morningPledgeEnabled, time: $settings.morningPledgeTime)
            reminderToggle("Night review", isOn: $settings.nightReviewEnabled, time: $settings.nightReviewTime)
            reminderToggle("Danger hour", isOn: $settings.dangerHourEnabled, time: $settings.dangerHourTime)

            if !status.isEmpty {
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            SteadyButton("Save and schedule") {
                Task {
                    let granted = await NotificationService.shared.requestAuthorization()
                    try? modelContext.save()
                    await NotificationService.shared.schedule(settings: settings, hidePreviews: hidePreviews)
                    status = granted ? "Reminders scheduled." : "Saved, but notification permission is off."
                    Haptics.success()
                }
            }
        }
    }
}

struct WidgetSettingsView: View {
    @AppStorage("steady.widget.showStreak") private var showStreak = true
    @AppStorage("steady.widget.showPledge") private var showPledge = true
    @AppStorage("steady.widget.showRescue") private var showRescue = true

    var body: some View {
        editShell("Widget Display") {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Widget preview")
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.primaryText)
                    if showStreak { Text("Current streak") }
                    if showPledge { Text("Today’s pledge") }
                    if showRescue { Text("Rescue shortcut") }
                }
                .foregroundStyle(SteadyTheme.secondaryText)
            }

            Toggle("Show streak", isOn: $showStreak)
            Toggle("Show pledge", isOn: $showPledge)
            Toggle("Show rescue shortcut", isOn: $showRescue)

            Text("These settings are ready for the widget extension target and control the in-app widget preview now.")
                .font(.footnote)
                .foregroundStyle(SteadyTheme.secondaryText)
        }
    }
}

struct PrivacyLockView: View {
    @ObservedObject var privacyService: PrivacyService

    var body: some View {
        VStack(spacing: 26) {
            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(SteadyTheme.primaryGradient)
                .frame(width: 128, height: 128)
                .background(SteadyTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))

            VStack(spacing: 10) {
                Text("Steady is locked.")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                Text("Your entries are private.")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            if let message = privacyService.lastErrorMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(SteadyTheme.warning)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            SteadyButton("Unlock Steady", systemImage: "faceid") {
                Task {
                    _ = await privacyService.authenticate()
                }
            }
        }
        .padding(24)
        .steadyScreenBackground()
    }
}

@MainActor
private func editShell<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
    NavigationStack {
        ScrollView {
            VStack(spacing: 18) {
                SectionHeader(title)
                content()
            }
            .padding(20)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .steadyScreenBackground()
    }
}

@MainActor
private func picker(_ title: String, selection: Binding<String>, options: [String]) -> some View {
    GlassCard {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(SteadyTheme.primaryText)
            Picker(title, selection: selection) {
                ForEach(options, id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            .pickerStyle(.menu)
            .tint(SteadyTheme.primaryAccent)
        }
    }
}

@MainActor
private func numericField(_ title: String, value: Binding<String>) -> some View {
    GlassCard {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(SteadyTheme.primaryText)
            TextField(title, text: value)
                .keyboardType(.decimalPad)
                .steadyTextField()
        }
    }
}

@MainActor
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

@MainActor
private func reminderToggle(_ title: String, isOn: Binding<Bool>, time: Binding<Date>) -> some View {
    GlassCard {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.headline)
                .foregroundStyle(SteadyTheme.primaryText)
        }
        .tint(SteadyTheme.primaryAccent)

        if isOn.wrappedValue {
            DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                .tint(SteadyTheme.primaryAccent)
                .foregroundStyle(SteadyTheme.primaryText)
        }
    }
}

@MainActor
private func optionalStringBinding(_ source: Binding<String?>) -> Binding<String> {
    Binding<String>(
        get: { source.wrappedValue ?? "" },
        set: { source.wrappedValue = $0.isEmpty ? nil : $0 }
    )
}

@MainActor
private extension View {
    func steadyTextField() -> some View {
        self
            .textFieldStyle(.plain)
            .foregroundStyle(SteadyTheme.primaryText)
            .padding(14)
            .background(SteadyTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
