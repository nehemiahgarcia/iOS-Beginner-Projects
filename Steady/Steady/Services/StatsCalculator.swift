import Foundation

struct Milestone: Identifiable {
    let id = UUID()
    let day: Int
    let title: String
    let subtitle: String
}

struct StatsSnapshot {
    let currentStreakDays: Int
    let currentStreakHours: Int
    let currentStreakMinutes: Int
    let currentStreakSeconds: Int
    let moneySaved: Double
    let timeReclaimedMinutes: Int
    let nextMilestone: Milestone?
    let topTrigger: String
    let dangerWindow: String
    let bestCopingAction: String
    let longestStreak: Int
    let currentStage: String
}

enum StatsCalculator {
    static let milestones: [Milestone] = [
        Milestone(day: 1, title: "1 Day", subtitle: "You started."),
        Milestone(day: 3, title: "3 Days", subtitle: "You broke the automatic cycle."),
        Milestone(day: 7, title: "7 Days", subtitle: "First real reset."),
        Milestone(day: 14, title: "14 Days", subtitle: "Discipline is forming."),
        Milestone(day: 30, title: "30 Days", subtitle: "You’re proving consistency."),
        Milestone(day: 60, title: "60 Days", subtitle: "Stronger rhythm."),
        Milestone(day: 90, title: "90 Days", subtitle: "New identity forming."),
        Milestone(day: 180, title: "180 Days", subtitle: "Deep change."),
        Milestone(day: 365, title: "365 Days", subtitle: "One year of choosing yourself.")
    ]

    static func snapshot(
        habit: Habit?,
        reviews: [DailyReview],
        urges: [UrgeLog],
        relapses: [RelapseLog],
        actions: [CopingAction],
        now: Date = .now
    ) -> StatsSnapshot {
        guard let habit else {
            return StatsSnapshot(
                currentStreakDays: 0,
                currentStreakHours: 0,
                currentStreakMinutes: 0,
                currentStreakSeconds: 0,
                moneySaved: 0,
                timeReclaimedMinutes: 0,
                nextMilestone: milestones.first,
                topTrigger: "Not enough data yet",
                dangerWindow: "Not enough data yet",
                bestCopingAction: "Not enough data yet",
                longestStreak: 0,
                currentStage: stage(for: 0)
            )
        }

        let startDate = currentStreakStart(habit: habit, relapses: relapses)
        let elapsed = max(0, now.timeIntervalSince(startDate))
        let days = Int(elapsed / 86_400)
        let hours = Int(elapsed / 3_600)
        let minutes = Int(elapsed / 60)
        let seconds = Int(elapsed)
        let nextMilestone = milestones.first { $0.day > days }

        return StatsSnapshot(
            currentStreakDays: days,
            currentStreakHours: hours,
            currentStreakMinutes: minutes,
            currentStreakSeconds: seconds,
            moneySaved: Double(days) * habit.costPerDay,
            timeReclaimedMinutes: days * habit.minutesPerDay,
            nextMilestone: nextMilestone,
            topTrigger: topTrigger(reviews: reviews, urges: urges, relapses: relapses),
            dangerWindow: dangerWindow(urges: urges, relapses: relapses),
            bestCopingAction: bestCopingAction(from: actions, urges: urges, reviews: reviews),
            longestStreak: longestStreak(habit: habit, relapses: relapses, now: now),
            currentStage: stage(for: days)
        )
    }

    static func currentStreakStart(habit: Habit, relapses: [RelapseLog]) -> Date {
        let latestReset = relapses
            .filter(\.resetStreak)
            .map(\.date)
            .max()

        if let latestReset, latestReset > habit.startDate {
            return latestReset
        }

        return habit.startDate
    }

    static func nextMilestoneDate(habit: Habit?, relapses: [RelapseLog], now: Date = .now) -> Date? {
        guard let habit else { return nil }
        let startDate = currentStreakStart(habit: habit, relapses: relapses)
        let elapsed = max(0, now.timeIntervalSince(startDate))
        let days = Int(elapsed / 86_400)
        guard let milestone = milestones.first(where: { $0.day > days }) else { return nil }
        return Calendar.current.date(byAdding: .day, value: milestone.day, to: startDate)
    }

    static func stage(for days: Int) -> String {
        switch days {
        case 0...7:
            return "Survival Mode"
        case 8...30:
            return "Pattern Recognition"
        case 31...90:
            return "Identity Building"
        default:
            return "Maintenance"
        }
    }

    private static func topTrigger(reviews: [DailyReview], urges: [UrgeLog], relapses: [RelapseLog]) -> String {
        var counts: [String: Int] = [:]
        for trigger in reviews.map(\.trigger) + urges.map(\.trigger) + relapses.map(\.trigger) {
            let cleaned = trigger.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else { continue }
            counts[cleaned, default: 0] += 1
        }

        return counts.max { $0.value < $1.value }?.key ?? "Not enough data yet"
    }

    private static func dangerWindow(urges: [UrgeLog], relapses: [RelapseLog]) -> String {
        var counts: [String: Int] = [:]
        for date in urges.map(\.date) + relapses.map(\.date) {
            counts[hourBucket(for: date), default: 0] += 1
        }

        return counts.max { $0.value < $1.value }?.key ?? "Not enough data yet"
    }

    private static func hourBucket(for date: Date) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<12:
            return "Morning"
        case 12..<17:
            return "Afternoon"
        case 17..<22:
            return "Evening"
        default:
            return "Late Night"
        }
    }

    private static func bestCopingAction(from actions: [CopingAction], urges: [UrgeLog], reviews: [DailyReview]) -> String {
        let persistedWinner = actions
            .filter { $0.timesUsed > 0 }
            .max { lhs, rhs in
                let lhsRate = Double(lhs.timesSuccessful) / Double(max(lhs.timesUsed, 1))
                let rhsRate = Double(rhs.timesSuccessful) / Double(max(rhs.timesUsed, 1))
                if lhsRate == rhsRate {
                    return lhs.timesUsed < rhs.timesUsed
                }
                return lhsRate < rhsRate
            }

        if let persistedWinner {
            return persistedWinner.name
        }

        var counts: [String: Int] = [:]
        for action in urges.filter(\.survived).map(\.copingActionUsed) + reviews.map(\.copingAction) {
            let cleaned = action.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else { continue }
            counts[cleaned, default: 0] += 1
        }

        return counts.max { $0.value < $1.value }?.key ?? "Not enough data yet"
    }

    private static func longestStreak(habit: Habit, relapses: [RelapseLog], now: Date) -> Int {
        let resetDates = relapses
            .filter(\.resetStreak)
            .map(\.date)
            .sorted()

        guard !resetDates.isEmpty else {
            return Int(max(0, now.timeIntervalSince(habit.startDate)) / 86_400)
        }

        var longest = 0
        var segmentStart = habit.startDate
        for reset in resetDates where reset > segmentStart {
            longest = max(longest, Int(reset.timeIntervalSince(segmentStart) / 86_400))
            segmentStart = reset
        }
        longest = max(longest, Int(max(0, now.timeIntervalSince(segmentStart)) / 86_400))
        return longest
    }
}
