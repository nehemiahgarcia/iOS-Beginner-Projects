import SwiftUI

enum SanctuaryTheme {
    static let background = Color(red: 0.01, green: 0.012, blue: 0.025)
    static let surface = Color.white.opacity(0.08)
    static let surfaceStrong = Color.white.opacity(0.14)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.70)
    static let textMuted = Color.white.opacity(0.45)
    static let gold = Color(red: 1.00, green: 0.24, blue: 0.78)
    static let coral = Color(red: 1.00, green: 0.32, blue: 0.28)
    static let blue = Color(red: 0.20, green: 0.36, blue: 1.00)
    static let violet = Color(red: 0.57, green: 0.22, blue: 1.00)
    static let teal = Color(red: 0.14, green: 0.82, blue: 0.78)

    static var sanctuaryMesh: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.01, green: 0.012, blue: 0.025),
                Color(red: 0.05, green: 0.06, blue: 0.12),
                Color(red: 0.10, green: 0.04, blue: 0.18),
                Color(red: 0.01, green: 0.012, blue: 0.025)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let moods: [LinearGradient] = [
        LinearGradient(colors: [blue, teal], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [violet, coral], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [gold, coral], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [teal, violet], startPoint: .topLeading, endPoint: .bottomTrailing)
    ]
}

struct SanctuaryBackground: View {
    var body: some View {
        ZStack {
            SanctuaryTheme.sanctuaryMesh
            RadialGradient(
                colors: [SanctuaryTheme.gold.opacity(0.18), .clear],
                center: .topTrailing,
                startRadius: 40,
                endRadius: 420
            )
            RadialGradient(
                colors: [SanctuaryTheme.teal.opacity(0.14), .clear],
                center: .bottomLeading,
                startRadius: 30,
                endRadius: 360
            )
        }
        .ignoresSafeArea()
    }
}

struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 18
    var strokeOpacity: Double = 0.18

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(strokeOpacity), lineWidth: 0.5)
            }
            .shadow(color: .black.opacity(0.22), radius: 24, x: 0, y: 14)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 18, strokeOpacity: Double = 0.18) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, strokeOpacity: strokeOpacity))
    }

    func sectionTitleStyle() -> some View {
        font(.system(.title3, design: .rounded, weight: .bold))
            .foregroundStyle(SanctuaryTheme.textPrimary)
    }

    @ViewBuilder
    func sanctuaryInlineNavigationTitle() -> some View {
        #if os(iOS) || os(visionOS)
        navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }

    @ViewBuilder
    func sanctuaryNavigationBarHidden(_ hidden: Bool) -> some View {
        #if os(iOS) || os(visionOS)
        navigationBarHidden(hidden)
        #else
        self
        #endif
    }

    @ViewBuilder
    func sanctuaryWordsAutocapitalization() -> some View {
        #if os(iOS) || os(visionOS)
        textInputAutocapitalization(.words)
        #else
        self
        #endif
    }

    @ViewBuilder
    func sanctuaryPlayerPresentation<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        #if os(iOS) || os(visionOS)
        fullScreenCover(isPresented: isPresented, content: content)
        #else
        sheet(isPresented: isPresented, content: content)
        #endif
    }
}

struct PrimarySanctuaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(.headline, design: .rounded, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .foregroundStyle(.black)
                .background(
                    LinearGradient(colors: [SanctuaryTheme.gold, .white], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
                .shadow(color: SanctuaryTheme.gold.opacity(0.32), radius: 22, x: 0, y: 10)
        }
        .buttonStyle(.plain)
    }
}

struct IconCircleButton: View {
    let systemImage: String
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.38, weight: .semibold))
                .frame(width: size, height: size)
                .foregroundStyle(.white)
                .glassCard(cornerRadius: size / 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(systemImage)
    }
}
