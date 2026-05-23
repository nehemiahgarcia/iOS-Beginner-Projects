import SwiftUI
import SwiftData

@main
struct SteadyApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
        .modelContainer(for: [
            UserProfile.self,
            Habit.self,
            WhyReason.self,
            Pledge.self,
            DailyReview.self,
            UrgeLog.self,
            RelapseLog.self,
            JournalEntry.self,
            ReminderSettings.self,
            AccountabilityContact.self,
            CopingAction.self
        ])
    }
}
