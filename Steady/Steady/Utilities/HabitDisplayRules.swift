import Foundation

enum HabitDisplayRules {
    private static let moneyCategories: Set<String> = [
        "Vaping",
        "Smoking",
        "Alcohol",
        "Gambling",
        "Sugar",
        "Social Media"
    ]

    private static let timeCategories: Set<String> = [
        "Porn",
        "Social Media",
        "Procrastination",
        "Gaming",
        "Gym Consistency",
        "Spiritual Discipline",
        "Other"
    ]

    static func tracksMoney(_ habit: Habit?) -> Bool {
        guard let habit else { return false }
        return habit.costPerDay > 0 && categorySupportsMoney(habit.category)
    }

    static func tracksTimeReclaimed(_ habit: Habit?) -> Bool {
        guard let habit else { return false }
        return habit.minutesPerDay > 0 && categorySupportsTime(habit.category)
    }

    static func categorySupportsMoney(_ category: String) -> Bool {
        moneyCategories.contains(category)
    }

    static func categorySupportsTime(_ category: String) -> Bool {
        timeCategories.contains(category)
    }
}
