import SwiftData
import SwiftUI

struct SplashView: View {
    @State private var appear = false

    var body: some View {
        ZStack {
            AmbientBackground()
            VStack(spacing: 18) {
                Text("AGAPE")
                    .font(.agapeTitle(44))
                    .tracking(2)
                Image(systemName: "cross")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(AgapeColor.mutedGold)
                Text("A quiet place\nto return to Scripture.")
                    .font(.agapeBody(13))
                    .foregroundStyle(AgapeColor.mutedText)
                    .multilineTextAlignment(.center)
            }
            .opacity(appear ? 1 : 0)
            .scaleEffect(appear ? 1 : 0.97)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) {
                appear = true
            }
        }
    }
}

struct IntroFlowView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var page = 0

    var body: some View {
        ZStack {
            AmbientBackground()
            TabView(selection: $page) {
                LandingView(begin: { page = 1 }, logIn: { page = 5 })
                    .tag(0)
                OnboardingPageView(
                    title: "This is\nnot about\npressure.",
                    subtitle: "A space to breathe.\nA space to be.",
                    buttonTitle: "Next",
                    action: { page = 2 }
                )
                .tag(1)
                OnboardingPageView(
                    title: "Seek\nwhat your heart\nis asking.",
                    subtitle: "God meets you in\nwhat you're feeling.",
                    buttonTitle: "Next",
                    action: { page = 3 }
                )
                .tag(2)
                OnboardingPageView(
                    title: "Reflect\nwithout\nnoise.",
                    subtitle: "Write freely.\nNo judgment.",
                    buttonTitle: "Next",
                    action: { page = 4 }
                )
                .tag(3)
                OnboardingPageView(
                    title: "You are\nnot alone.",
                    subtitle: "He is with you in\nevery season.",
                    buttonTitle: "Begin",
                    action: { page = 5 }
                )
                .tag(4)
                SignInView(continueAsGuest: enterGuest)
                    .tag(5)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
    }

    private func enterGuest() {
        let profile = UserProfile(isGuest: true, hasCompletedOnboarding: true)
        modelContext.insert(profile)
        try? modelContext.save()
        appState.enterGuestMode()
    }
}

struct LandingView: View {
    var begin: () -> Void
    var logIn: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Spacer()
            Text("Be still,\nand know\nthat I am God.")
                .font(.agapeTitle(38))
                .lineSpacing(4)
            Text("Psalm 46:10")
                .font(.agapeCaption())
                .foregroundStyle(AgapeColor.mutedGold)
            Spacer()
            VStack(spacing: 12) {
                GoldButton(title: "Begin Journey", systemImage: nil, action: begin)
                AgapeButton(title: "Log In", systemImage: nil, action: logIn)
            }
        }
        .padding(AgapeSpacing.page)
        .agapeScreen()
    }
}

struct OnboardingPageView: View {
    var title: String
    var subtitle: String
    var buttonTitle: String
    var action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            Spacer()
            Text(title)
                .font(.agapeTitle(38))
                .lineSpacing(4)
            Text(subtitle)
                .font(.agapeBody(15))
                .foregroundStyle(AgapeColor.mutedText)
                .lineSpacing(5)
            Spacer()
            GoldButton(title: buttonTitle, systemImage: nil, action: action)
        }
        .padding(AgapeSpacing.page)
        .agapeScreen()
    }
}

struct SignInView: View {
    var continueAsGuest: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Welcome\nto AGAPE")
                .font(.agapeTitle(36))
                .multilineTextAlignment(.center)
            Text("Continue your journey.")
                .font(.agapeBody(14))
                .foregroundStyle(AgapeColor.mutedText)
            Spacer()
            VStack(spacing: 12) {
                AgapeButton(title: "Continue with Apple", systemImage: "apple.logo", action: continueAsGuest)
                AgapeButton(title: "Continue with Google", systemImage: "g.circle", action: continueAsGuest)
                GoldButton(title: "Continue as Guest", systemImage: "person", action: continueAsGuest)
            }
        }
        .padding(AgapeSpacing.page)
        .agapeScreen()
    }
}

