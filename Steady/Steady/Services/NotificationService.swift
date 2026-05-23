import Foundation
import UserNotifications

@MainActor
final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func schedule(settings: ReminderSettings, hidePreviews: Bool) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [
            "steady.morningPledge",
            "steady.nightReview",
            "steady.dangerHour"
        ])

        if settings.morningPledgeEnabled {
            await scheduleDaily(
                identifier: "steady.morningPledge",
                title: "Steady",
                body: hidePreviews ? "Open Steady for your reminder." : "Start steady. Make today’s pledge.",
                time: settings.morningPledgeTime
            )
        }

        if settings.nightReviewEnabled {
            await scheduleDaily(
                identifier: "steady.nightReview",
                title: "Steady",
                body: hidePreviews ? "Open Steady for your reminder." : "Take 60 seconds to review your day.",
                time: settings.nightReviewTime
            )
        }

        if settings.dangerHourEnabled {
            await scheduleDaily(
                identifier: "steady.dangerHour",
                title: "Steady",
                body: hidePreviews ? "Open Steady for your reminder." : "Your danger window is near. Open Steady before the urge gets loud.",
                time: settings.dangerHourTime
            )
        }
    }

    private func scheduleDaily(identifier: String, title: String, body: String, time: Date) async {
        var dateComponents = Calendar.current.dateComponents([.hour, .minute], from: time)
        dateComponents.second = 0

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
