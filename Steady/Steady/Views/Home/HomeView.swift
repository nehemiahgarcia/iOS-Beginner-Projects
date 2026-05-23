import SwiftUI
import SwiftData
import Combine

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Query(filter: #Predicate<Habit> { $0.isActive }) private var habits: [Habit]
    @Query(sort: \Pledge.date, order: .reverse) private var pledges: [Pledge]
    @Query(sort: \DailyReview.date, order: .reverse) private var reviews: [DailyReview]
    @Query(sort: \UrgeLog.date, order: .reverse) private var urges: [UrgeLog]
    @Query(sort: \RelapseLog.date, order: .reverse) private var relapses: [RelapseLog]
    @Query private var actions: [CopingAction]

    @State private var showPledge = false
    @State private var showReview = false
    @State private var showRelapseFlow = false

    private var habit: Habit? {
        habits.first
    }

    private func stats(now: Date) -> StatsSnapshot {
        StatsCalculator.snapshot(
            habit: habit,
            reviews: reviews,
            urges: urges,
            relapses: relapses,
            actions: actions,
            now: now
        )
    }

    private var todayPledge: Pledge? {
        pledges.first { $0.date.isToday }
    }

    private var todayReview: DailyReview? {
        reviews.first { $0.date.isToday }
    }

    private var todayUrges: Int {
        urges.filter { $0.date.isToday }.count
    }

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                let snapshot = stats(now: timeline.date)
                ScrollView {
                    VStack(spacing: 22) {
                        header

                        LiveStreakOrb(seconds: snapshot.currentStreakSeconds)
                            .padding(.vertical, 4)

                        HStack(spacing: 12) {
                            miniStat("\(snapshot.currentStreakHours)", label: "hours", icon: "clock.fill")
                            miniStat("\(snapshot.currentStreakMinutes.formatted())", label: "minutes", icon: "timer")
                            miniStat("\((snapshot.currentStreakSeconds % 60).formatted())", label: "seconds", icon: "stopwatch.fill")
                        }

                        if HabitDisplayRules.tracksMoney(habit) || HabitDisplayRules.tracksTimeReclaimed(habit) {
                            HStack(spacing: 12) {
                                if HabitDisplayRules.tracksMoney(habit) {
                                    miniStat(currency(snapshot.moneySaved), label: "saved", icon: "banknote.fill")
                                }
                                if HabitDisplayRules.tracksTimeReclaimed(habit) {
                                    miniStat(timeText(snapshot.timeReclaimedMinutes), label: "reclaimed", icon: "hourglass")
                                }
                            }
                        }

                        EmergencyButton {
                            Haptics.warning()
                            appState.showRescueFlow = true
                        }

                        SteadyButton("Log slip or relapse", systemImage: "arrow.counterclockwise.circle.fill", style: .secondary) {
                            showRelapseFlow = true
                        }

                        todayCards

                        milestoneCard(snapshot: snapshot, now: timeline.date)
                    }
                    .padding(20)
                    .padding(.bottom, 80)
                }
            }
            .navigationTitle("Home")
            .toolbar(.hidden, for: .navigationBar)
            .steadyScreenBackground()
            .sheet(isPresented: $showPledge) {
                MorningPledgeView()
            }
            .sheet(isPresented: $showReview) {
                NightReviewStartView()
            }
            .fullScreenCover(isPresented: $showRelapseFlow) {
                RelapseFlowView()
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.subheadline)
                    .foregroundStyle(SteadyTheme.secondaryText)
                Text(habit?.name ?? "Steady")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)
            }

            Spacer()

            Image(systemName: "bell.badge.fill")
                .foregroundStyle(SteadyTheme.secondaryText)
                .frame(width: 42, height: 42)
                .background(SteadyTheme.card)
                .clipShape(Circle())
        }
    }

    private var todayCards: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Today")
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.primaryText)
                    Spacer()
                    Text("summary")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SteadyTheme.mutedText)
                }

                dashboardRow(
                    icon: "hand.raised.fill",
                    title: "Pledge",
                    value: todayPledge?.wasCompleted == true ? "Completed" : "Pending",
                    tint: todayPledge?.wasCompleted == true ? SteadyTheme.success : SteadyTheme.warning
                ) {
                    showPledge = true
                }

                dashboardRow(
                    icon: "moon.stars.fill",
                    title: "Review",
                    value: todayReview == nil ? "Pending" : "Logged",
                    tint: todayReview == nil ? SteadyTheme.warning : SteadyTheme.success
                ) {
                    showReview = true
                }

                dashboardRow(
                    icon: "waveform.path.ecg",
                    title: "Urges",
                    value: "\(todayUrges) today",
                    tint: SteadyTheme.primaryAccent
                ) {
                    appState.showRescueFlow = true
                }
            }
        }
    }

    private func milestoneCard(snapshot: StatsSnapshot, now: Date) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Label("Next milestone", systemImage: "flag.checkered")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                if let next = snapshot.nextMilestone {
                    Text(milestoneCountdownText(to: next, now: now))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(SteadyTheme.primaryText)
                    Text(next.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(SteadyTheme.secondaryText)
                } else {
                    Text("All v1 milestones unlocked.")
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.success)
                }
            }
        }
    }

    private func miniStat(_ value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(SteadyTheme.secondaryAccent)
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundStyle(SteadyTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(SteadyTheme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(SteadyTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func dashboardRow(icon: String, title: String, value: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                    .frame(width: 34, height: 34)
                    .background(tint.opacity(0.12))
                    .clipShape(Circle())
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SteadyTheme.primaryText)
                Spacer()
                Text(value)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tint)
            }
            .padding(12)
            .background(SteadyTheme.elevatedCard.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12:
            return "Good morning"
        case 12..<18:
            return "Good afternoon"
        default:
            return "Good evening"
        }
    }

    private func currency(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0)))
    }

    private func timeText(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let hours = minutes / 60
        let remainder = minutes % 60
        return remainder == 0 ? "\(hours)h" : "\(hours)h \(remainder)m"
    }

    private func milestoneCountdownText(to milestone: Milestone, now: Date) -> String {
        guard let targetDate = StatsCalculator.nextMilestoneDate(habit: habit, relapses: relapses, now: now) else {
            return milestone.title
        }

        let remaining = max(0, Int(targetDate.timeIntervalSince(now)))
        let days = remaining / 86_400
        let hours = (remaining % 86_400) / 3_600
        let minutes = (remaining % 3_600) / 60
        let seconds = remaining % 60

        if days > 0 {
            return "\(days)d \(hours)h until \(milestone.title)"
        }
        if hours > 0 {
            return "\(hours)h \(minutes)m until \(milestone.title)"
        }
        return "\(minutes)m \(seconds)s until \(milestone.title)"
    }
}
