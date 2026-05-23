import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var createdAt: Date
    var hasCompletedOnboarding: Bool
    var selectedTheme: String
    var faceIDEnabled: Bool
    var hideNotificationPreviews: Bool

    init(
        id: UUID = UUID(),
        name: String = "",
        createdAt: Date = .now,
        hasCompletedOnboarding: Bool = false,
        selectedTheme: String = "Midnight Sanctuary",
        faceIDEnabled: Bool = false,
        hideNotificationPreviews: Bool = false
    ) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.selectedTheme = selectedTheme
        self.faceIDEnabled = faceIDEnabled
        self.hideNotificationPreviews = hideNotificationPreviews
    }
}

@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String
    var startDate: Date
    var goalType: String
    var costPerDay: Double
    var minutesPerDay: Int
    var dangerWindows: String
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        category: String,
        startDate: Date,
        goalType: String,
        costPerDay: Double = 0,
        minutesPerDay: Int = 0,
        dangerWindows: [String] = [],
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.startDate = startDate
        self.goalType = goalType
        self.costPerDay = costPerDay
        self.minutesPerDay = minutesPerDay
        self.dangerWindows = dangerWindows.steadyEncodedList
        self.isActive = isActive
    }

    var dangerWindowList: [String] {
        get { dangerWindows.steadyDecodedList }
        set { dangerWindows = newValue.steadyEncodedList }
    }
}

@Model
final class WhyReason {
    @Attribute(.unique) var id: UUID
    var reasonText: String
    var emergencyLetter: String
    var photoPath: String?
    var voiceNotePath: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        reasonText: String = "",
        emergencyLetter: String = "",
        photoPath: String? = nil,
        voiceNotePath: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.reasonText = reasonText
        self.emergencyLetter = emergencyLetter
        self.photoPath = photoPath
        self.voiceNotePath = voiceNotePath
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class Pledge {
    @Attribute(.unique) var id: UUID
    var date: Date
    var text: String
    var completedAt: Date?
    var wasCompleted: Bool

    init(
        id: UUID = UUID(),
        date: Date = .now,
        text: String = "Today, I choose the person I’m becoming.",
        completedAt: Date? = nil,
        wasCompleted: Bool = false
    ) {
        self.id = id
        self.date = date
        self.text = text
        self.completedAt = completedAt
        self.wasCompleted = wasCompleted
    }
}

@Model
final class DailyReview {
    @Attribute(.unique) var id: UUID
    var date: Date
    var stayedSteadyStatus: String
    var difficulty: Int
    var mood: String
    var trigger: String
    var copingAction: String
    var note: String

    init(
        id: UUID = UUID(),
        date: Date = .now,
        stayedSteadyStatus: String,
        difficulty: Int,
        mood: String,
        trigger: String,
        copingAction: String,
        note: String = ""
    ) {
        self.id = id
        self.date = date
        self.stayedSteadyStatus = stayedSteadyStatus
        self.difficulty = difficulty
        self.mood = mood
        self.trigger = trigger
        self.copingAction = copingAction
        self.note = note
    }
}

@Model
final class UrgeLog {
    @Attribute(.unique) var id: UUID
    var date: Date
    var trigger: String
    var intensity: Int
    var durationMinutes: Int
    var copingActionUsed: String
    var survived: Bool
    var note: String

    init(
        id: UUID = UUID(),
        date: Date = .now,
        trigger: String,
        intensity: Int = 5,
        durationMinutes: Int = 10,
        copingActionUsed: String = "",
        survived: Bool = true,
        note: String = ""
    ) {
        self.id = id
        self.date = date
        self.trigger = trigger
        self.intensity = intensity
        self.durationMinutes = durationMinutes
        self.copingActionUsed = copingActionUsed
        self.survived = survived
        self.note = note
    }
}

@Model
final class RelapseLog {
    @Attribute(.unique) var id: UUID
    var date: Date
    var relapseType: String
    var trigger: String
    var emotion: String
    var location: String
    var whatHappened: String
    var whatCouldHelpNextTime: String
    var resetStreak: Bool

    init(
        id: UUID = UUID(),
        date: Date = .now,
        relapseType: String,
        trigger: String,
        emotion: String,
        location: String,
        whatHappened: String,
        whatCouldHelpNextTime: String,
        resetStreak: Bool = false
    ) {
        self.id = id
        self.date = date
        self.relapseType = relapseType
        self.trigger = trigger
        self.emotion = emotion
        self.location = location
        self.whatHappened = whatHappened
        self.whatCouldHelpNextTime = whatCouldHelpNextTime
        self.resetStreak = resetStreak
    }
}

@Model
final class JournalEntry {
    @Attribute(.unique) var id: UUID
    var date: Date
    var title: String
    var content: String
    var mood: String
    var trigger: String
    var tags: String
    var voiceNotePath: String?

    init(
        id: UUID = UUID(),
        date: Date = .now,
        title: String = "Private note",
        content: String,
        mood: String = "",
        trigger: String = "",
        tags: [String] = [],
        voiceNotePath: String? = nil
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.content = content
        self.mood = mood
        self.trigger = trigger
        self.tags = tags.steadyEncodedList
        self.voiceNotePath = voiceNotePath
    }

    var tagList: [String] {
        get { tags.steadyDecodedList }
        set { tags = newValue.steadyEncodedList }
    }
}

@Model
final class ReminderSettings {
    @Attribute(.unique) var id: UUID
    var morningPledgeEnabled: Bool
    var morningPledgeTime: Date
    var nightReviewEnabled: Bool
    var nightReviewTime: Date
    var dangerHourEnabled: Bool
    var dangerHourTime: Date

    init(
        id: UUID = UUID(),
        morningPledgeEnabled: Bool = true,
        morningPledgeTime: Date = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: .now) ?? .now,
        nightReviewEnabled: Bool = true,
        nightReviewTime: Date = Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: .now) ?? .now,
        dangerHourEnabled: Bool = true,
        dangerHourTime: Date = Calendar.current.date(bySettingHour: 22, minute: 45, second: 0, of: .now) ?? .now
    ) {
        self.id = id
        self.morningPledgeEnabled = morningPledgeEnabled
        self.morningPledgeTime = morningPledgeTime
        self.nightReviewEnabled = nightReviewEnabled
        self.nightReviewTime = nightReviewTime
        self.dangerHourEnabled = dangerHourEnabled
        self.dangerHourTime = dangerHourTime
    }
}

@Model
final class AccountabilityContact {
    @Attribute(.unique) var id: UUID
    var name: String
    var phoneNumber: String
    var messageTemplate: String

    init(
        id: UUID = UUID(),
        name: String = "",
        phoneNumber: String = "",
        messageTemplate: String = "Hey, I’m having a hard urge right now. Can you check on me for 10 minutes?"
    ) {
        self.id = id
        self.name = name
        self.phoneNumber = phoneNumber
        self.messageTemplate = messageTemplate
    }
}

@Model
final class CopingAction {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconName: String
    var timesUsed: Int
    var timesSuccessful: Int

    init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        timesUsed: Int = 0,
        timesSuccessful: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.timesUsed = timesUsed
        self.timesSuccessful = timesSuccessful
    }
}
