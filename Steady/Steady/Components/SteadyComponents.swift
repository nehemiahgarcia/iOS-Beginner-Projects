import SwiftUI

struct GlassCard<Content: View>: View {
    let padding: CGFloat
    @ViewBuilder var content: Content

    init(padding: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(SteadyTheme.card.opacity(0.94))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            )
    }
}

struct SteadyButton: View {
    enum Style {
        case primary
        case secondary
        case calm
        case destructive
    }

    let title: String
    let systemImage: String?
    let style: Style
    let action: () -> Void

    init(_ title: String, systemImage: String? = nil, style: Style = .primary, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.action = action
    }

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary:
            SteadyTheme.primaryGradient
        case .secondary:
            SteadyTheme.elevatedCard
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(.white.opacity(0.08), lineWidth: 1)
                )
        case .calm:
            SteadyTheme.calmGradient
        case .destructive:
            SteadyTheme.emergencyGradient
        }
    }
}

struct EmergencyButton: View {
    let action: () -> Void

    var body: some View {
        SteadyButton("I need help now", systemImage: "sos", style: .destructive, action: action)
            .accessibilityLabel("I need help now")
    }
}

struct StreakOrb: View {
    let days: Int
    let subtitle: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.06), lineWidth: 18)

            Circle()
                .trim(from: 0, to: min(1, CGFloat(max(days, 1)) / 30))
                .stroke(
                    AngularGradient(
                        colors: [SteadyTheme.secondaryAccent, SteadyTheme.primaryAccent, .white.opacity(0.75), SteadyTheme.primaryAccent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: SteadyTheme.primaryAccent.opacity(0.55), radius: 18)

            VStack(spacing: 4) {
                Text("\(days)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundStyle(SteadyTheme.primaryText)
                    .minimumScaleFactor(0.7)
                Text(subtitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SteadyTheme.secondaryText)
            }
        }
        .frame(width: 220, height: 220)
    }
}

struct LiveStreakOrb: View {
    let seconds: Int

    private var days: Int { seconds / 86_400 }
    private var hours: Int { (seconds % 86_400) / 3_600 }
    private var minutes: Int { (seconds % 3_600) / 60 }
    private var remainingSeconds: Int { seconds % 60 }
    private var progress: CGFloat {
        if days == 0 {
            return max(0.02, min(1, CGFloat(seconds) / 86_400))
        }
        return max(0.05, min(1, CGFloat(days % 30) / 30))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.06), lineWidth: 18)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [SteadyTheme.secondaryAccent, SteadyTheme.primaryAccent, .white.opacity(0.72), SteadyTheme.secondaryAccent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: SteadyTheme.primaryAccent.opacity(0.45), radius: 18)

            VStack(spacing: 6) {
                if days == 0 {
                    Text(String(format: "%02d:%02d:%02d", hours, minutes, remainingSeconds))
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(SteadyTheme.primaryText)
                        .minimumScaleFactor(0.72)
                    Text("steady so far")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SteadyTheme.secondaryText)
                } else {
                    Text("\(days)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundStyle(SteadyTheme.primaryText)
                    Text(days == 1 ? "day steady" : "days steady")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SteadyTheme.secondaryText)
                    Text(String(format: "%02dh %02dm %02ds", hours, minutes, remainingSeconds))
                        .font(.caption.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(SteadyTheme.mutedText)
                }
            }
            .padding(.horizontal, 24)
        }
        .frame(width: 240, height: 240)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: systemImage)
                    .font(.headline)
                    .foregroundStyle(tint)
                    .frame(width: 34, height: 34)
                    .background(tint.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(SteadyTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }
        }
    }
}

struct HabitOptionCard: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isSelected ? .white : SteadyTheme.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 94)
            .background(SteadyTheme.card)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? SteadyTheme.primaryAccent : .white.opacity(0.07), lineWidth: isSelected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct SelectableChip: View {
    let title: String
    let isSelected: Bool
    let systemImage: String?
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(isSelected ? .white : SteadyTheme.secondaryText)
            .padding(.horizontal, 14)
            .frame(height: 42)
            .background(isSelected ? SteadyTheme.primaryAccent.opacity(0.85) : SteadyTheme.card)
            .overlay(
                Capsule()
                    .stroke(isSelected ? SteadyTheme.primaryAccent : .white.opacity(0.08), lineWidth: 1)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(SteadyTheme.primaryText)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StepProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { proxy in
                let progress = CGFloat(currentStep) / CGFloat(max(totalSteps, 1))
                RoundedRectangle(cornerRadius: 4)
                    .fill(.white.opacity(0.08))
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(SteadyTheme.primaryGradient)
                            .frame(width: proxy.size.width * progress)
                    }
            }
            .frame(height: 6)

            Text("Step \(currentStep) of \(totalSteps)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(SteadyTheme.mutedText)
        }
    }
}

struct RescueStepContainer<Content: View>: View {
    let step: Int
    let title: String
    let subtitle: String
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 24) {
                    StepProgressBar(currentStep: step, totalSteps: 5)
                    SectionHeader(title, subtitle: subtitle)
                    content
                }
                .frame(maxWidth: min(proxy.size.width - 40, 700), alignment: .center)
                .padding(.horizontal, 20)
                .padding(.top, 74)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .steadyScreenBackground()
    }
}

struct JournalEntryCard: View {
    let title: String
    let subtitle: String
    let preview: String
    let icon: String
    let tint: Color

    var body: some View {
        GlassCard(padding: 16) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(tint)
                    .frame(width: 34, height: 34)
                    .background(tint.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.primaryText)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(SteadyTheme.secondaryText)
                    Text(preview)
                        .font(.subheadline)
                        .foregroundStyle(SteadyTheme.secondaryText)
                        .lineLimit(2)
                }
            }
        }
    }
}

struct MilestoneCard: View {
    let milestone: Milestone
    let isUnlocked: Bool

    var body: some View {
        GlassCard(padding: 16) {
            HStack(spacing: 14) {
                Image(systemName: isUnlocked ? "checkmark.seal.fill" : "lock.fill")
                    .font(.title3)
                    .foregroundStyle(isUnlocked ? SteadyTheme.success : SteadyTheme.mutedText)
                    .frame(width: 44, height: 44)
                    .background((isUnlocked ? SteadyTheme.success : SteadyTheme.mutedText).opacity(0.12))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(milestone.title)
                        .font(.headline)
                        .foregroundStyle(SteadyTheme.primaryText)
                    Text(milestone.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(SteadyTheme.secondaryText)
                }
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String?
    let tint: Color

    init(icon: String, title: String, value: String? = nil, tint: Color = SteadyTheme.primaryAccent) {
        self.icon = icon
        self.title = title
        self.value = value
        self.tint = tint
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(SteadyTheme.primaryText)

            Spacer()

            if let value {
                Text(value)
                    .font(.caption)
                    .foregroundStyle(SteadyTheme.secondaryText)
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(SteadyTheme.mutedText)
        }
        .padding(.vertical, 8)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(SteadyTheme.primaryAccent)
                .frame(width: 64, height: 64)
                .background(SteadyTheme.primaryAccent.opacity(0.12))
                .clipShape(Circle())
            Text(title)
                .font(.headline)
                .foregroundStyle(SteadyTheme.primaryText)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(SteadyTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(26)
        .frame(maxWidth: .infinity)
        .background(SteadyTheme.card.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
