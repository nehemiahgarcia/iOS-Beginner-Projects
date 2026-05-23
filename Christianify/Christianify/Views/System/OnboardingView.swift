import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var glow = false

    var body: some View {
        ZStack {
            SanctuaryBackground()

            VStack(spacing: 28) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(SanctuaryTheme.gold.opacity(glow ? 0.22 : 0.08))
                        .frame(width: 210, height: 210)
                        .blur(radius: 18)

                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 82, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(colors: [.white, SanctuaryTheme.gold], startPoint: .top, endPoint: .bottom)
                        )
                        .shadow(color: SanctuaryTheme.gold.opacity(0.46), radius: 26)
                }
                .scaleEffect(glow ? 1.04 : 0.98)

                VStack(spacing: 8) {
                    Text("Christianify")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("By Nehemiah")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .tracking(3)
                        .textCase(.uppercase)
                        .foregroundStyle(SanctuaryTheme.textSecondary)
                }

                Spacer()

                PrimarySanctuaryButton(title: "Activate Sanctuary Mode", systemImage: "sparkles") {
                    hasSeenOnboarding = true
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                glow = true
            }
        }
    }
}

#Preview {
    OnboardingView()
}
