import SwiftUI
import SwiftData

struct MorningPledgeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.startDate) private var habits: [Habit]
    @Query(sort: \Pledge.date, order: .reverse) private var pledges: [Pledge]
    @Query(sort: \RelapseLog.date, order: .reverse) private var relapses: [RelapseLog]

    @State private var isComplete = false

    private var dayCount: Int {
        guard let habit = habits.first(where: \.isActive) else { return 0 }
        let start = StatsCalculator.currentStreakStart(habit: habit, relapses: relapses)
        return Int(max(0, Date().timeIntervalSince(start)) / 86_400)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                if isComplete {
                    PledgeCompleteView(dayCount: dayCount) {
                        dismiss()
                    }
                } else {
                    Spacer()

                    VStack(spacing: 14) {
                        Text("Today’s pledge")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(SteadyTheme.primaryText)

                        Text("Today, I choose the person I’m becoming.")
                            .font(.title3.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(SteadyTheme.secondaryText)
                            .padding(.horizontal, 12)
                    }

                    HoldToCommitButton {
                        completePledge()
                    }

                    Spacer()
                }
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(SteadyTheme.secondaryText)
                }
            }
            .steadyScreenBackground()
        }
    }

    private func completePledge() {
        if let existing = pledges.first(where: { $0.date.isToday }) {
            existing.wasCompleted = true
            existing.completedAt = .now
        } else {
            modelContext.insert(Pledge(date: .now, completedAt: .now, wasCompleted: true))
        }

        try? modelContext.save()
        Haptics.success()

        withAnimation(.snappy) {
            isComplete = true
        }
    }
}

private struct HoldToCommitButton: View {
    let action: () -> Void
    @GestureState private var isPressing = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(SteadyTheme.primaryGradient)
                .frame(height: 86)
                .shadow(color: SteadyTheme.primaryAccent.opacity(0.32), radius: 22)

            HStack(spacing: 12) {
                Image(systemName: isPressing ? "checkmark.circle.fill" : "hand.tap.fill")
                    .font(.title3)
                Text(isPressing ? "Keep holding" : "Hold to commit")
                    .font(.headline.weight(.bold))
            }
            .foregroundStyle(.white)
        }
        .scaleEffect(isPressing ? 0.98 : 1)
        .animation(.snappy, value: isPressing)
        .gesture(
            LongPressGesture(minimumDuration: 0.8)
                .updating($isPressing) { value, state, _ in
                    state = value
                }
                .onEnded { _ in
                    action()
                }
        )
    }
}

struct PledgeCompleteView: View {
    let dayCount: Int
    let doneAction: () -> Void

    var body: some View {
        VStack(spacing: 26) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 84))
                .foregroundStyle(SteadyTheme.success)
                .shadow(color: SteadyTheme.success.opacity(0.35), radius: 22)

            VStack(spacing: 10) {
                Text("You committed today.")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                    .multilineTextAlignment(.center)

                Text("Day \(dayCount) continues.")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            Spacer()

            SteadyButton("Return home") {
                doneAction()
            }
        }
    }
}
