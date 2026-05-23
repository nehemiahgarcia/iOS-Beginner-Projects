import SwiftUI
import SwiftData
import Charts

struct SteadyProgressView: View {
    @Query(filter: #Predicate<Habit> { $0.isActive }) private var habits: [Habit]
    @Query(sort: \DailyReview.date, order: .reverse) private var reviews: [DailyReview]
    @Query(sort: \UrgeLog.date, order: .reverse) private var urges: [UrgeLog]
    @Query(sort: \RelapseLog.date, order: .reverse) private var relapses: [RelapseLog]
    @Query private var actions: [CopingAction]

    @State private var showMilestones = false

    private var stats: StatsSnapshot {
        StatsCalculator.snapshot(
            habit: habits.first,
            reviews: reviews,
            urges: urges,
            relapses: relapses,
            actions: actions
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header

                    GlassCard {
                        HStack(spacing: 16) {
                            Image(systemName: "sun.max.circle.fill")
                                .font(.system(size: 42))
                                .foregroundStyle(SteadyTheme.primaryGradient)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(stats.currentStreakDays) days")
                                    .font(.title.weight(.bold))
                                    .foregroundStyle(SteadyTheme.primaryText)
                                Text("Current stage: \(stats.currentStage)")
                                    .font(.subheadline)
                                    .foregroundStyle(SteadyTheme.secondaryText)
                                Text("Longest streak: \(stats.longestStreak) days")
                                    .font(.caption)
                                    .foregroundStyle(SteadyTheme.mutedText)
                            }
                        }
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        if HabitDisplayRules.tracksMoney(habits.first) {
                            StatCard(title: "Money saved", value: currency(stats.moneySaved), systemImage: "banknote.fill", tint: SteadyTheme.success)
                        }
                        if HabitDisplayRules.tracksTimeReclaimed(habits.first) {
                            StatCard(title: "Time reclaimed", value: timeText(stats.timeReclaimedMinutes), systemImage: "clock.fill", tint: SteadyTheme.secondaryAccent)
                        }
                        StatCard(title: "Urges overcome", value: "\(urges.filter(\.survived).count)", systemImage: "waveform.path.ecg", tint: SteadyTheme.primaryAccent)
                        StatCard(title: "Reviews logged", value: "\(reviews.count)", systemImage: "moon.stars.fill", tint: SteadyTheme.warning)
                    }

                    insightsCard
                    urgeChartCard

                    Button {
                        showMilestones = true
                    } label: {
                        HStack {
                            Text("Milestones")
                                .font(.headline)
                                .foregroundStyle(SteadyTheme.primaryText)
                            Spacer()
                            Text(stats.nextMilestone?.title ?? "Complete")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(SteadyTheme.primaryAccent)
                            Image(systemName: "chevron.right")
                                .foregroundStyle(SteadyTheme.mutedText)
                        }
                        .padding(20)
                        .background(SteadyTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .navigationDestination(isPresented: $showMilestones) {
                MilestonesView(currentDays: stats.currentStreakDays)
            }
            .toolbar(.hidden, for: .navigationBar)
            .steadyScreenBackground()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Progress")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(SteadyTheme.primaryText)
            Text("Rewarding progress, not diagnosis or treatment.")
                .font(.subheadline)
                .foregroundStyle(SteadyTheme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var insightsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Insights")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                insightRow("Top trigger", value: stats.topTrigger, icon: "target")
                insightRow("Danger window", value: stats.dangerWindow, icon: "clock.badge.exclamationmark")
                insightRow("Best coping action", value: stats.bestCopingAction, icon: "figure.walk")
            }
        }
    }

    private var urgeChartCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Urge waves")
                    .font(.headline)
                    .foregroundStyle(SteadyTheme.primaryText)

                if urgePoints.isEmpty {
                    EmptyStateView(
                        icon: "chart.xyaxis.line",
                        title: "No urge chart yet",
                        message: "Rescue logs will create a simple trend here."
                    )
                } else {
                    Chart(urgePoints) { point in
                        BarMark(
                            x: .value("Date", point.date, unit: .day),
                            y: .value("Urges", point.count)
                        )
                        .foregroundStyle(SteadyTheme.primaryAccent.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 2))
                    }
                    .frame(height: 190)
                }
            }
        }
    }

    private var urgePoints: [DailyUrgePoint] {
        let grouped = Dictionary(grouping: urges) { $0.date.steadyStartOfDay }
        return grouped.map { DailyUrgePoint(date: $0.key, count: $0.value.count) }
            .sorted { $0.date < $1.date }
    }

    private func insightRow(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(SteadyTheme.primaryAccent)
                .frame(width: 32, height: 32)
                .background(SteadyTheme.primaryAccent.opacity(0.12))
                .clipShape(Circle())
            Text(title)
                .font(.subheadline)
                .foregroundStyle(SteadyTheme.secondaryText)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SteadyTheme.primaryText)
                .multilineTextAlignment(.trailing)
        }
    }

    private func currency(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0)))
    }

    private func timeText(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)m"
        }
        let hours = minutes / 60
        let remainder = minutes % 60
        return remainder == 0 ? "\(hours)h" : "\(hours)h \(remainder)m"
    }
}

private struct DailyUrgePoint: Identifiable {
    let id = UUID()
    let date: Date
    let count: Int
}

struct MilestonesView: View {
    let currentDays: Int

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SectionHeader("Milestones", subtitle: "Unlocked by days steady.")

                ForEach(StatsCalculator.milestones) { milestone in
                    MilestoneCard(milestone: milestone, isUnlocked: currentDays >= milestone.day)
                }
            }
            .padding(20)
        }
        .navigationTitle("Milestones")
        .navigationBarTitleDisplayMode(.inline)
        .steadyScreenBackground()
    }
}
