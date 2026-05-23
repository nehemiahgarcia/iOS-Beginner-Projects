import SwiftUI

enum SteadyTheme {
    static let themeNameKey = "steady.selectedTheme"
    static let availableThemes = ["Midnight Sanctuary", "Dawn Calm", "Forest Focus", "Clean Light"]

    static var currentThemeName: String {
        UserDefaults.standard.string(forKey: themeNameKey) ?? "Midnight Sanctuary"
    }

    static var palette: ThemePalette {
        switch currentThemeName {
        case "Dawn Calm":
            return ThemePalette(
                background: Color(hex: "FFF7ED"),
                card: Color(hex: "FFFFFF"),
                elevatedCard: Color(hex: "FFEDD5"),
                primaryAccent: Color(hex: "0F766E"),
                secondaryAccent: Color(hex: "7C3AED"),
                emergencyAccent: Color(hex: "DC2626"),
                success: Color(hex: "16A34A"),
                warning: Color(hex: "D97706"),
                primaryText: Color(hex: "111827"),
                secondaryText: Color(hex: "4B5563"),
                mutedText: Color(hex: "6B7280"),
                preferredScheme: .light
            )
        case "Forest Focus":
            return ThemePalette(
                background: Color(hex: "07130E"),
                card: Color(hex: "102019"),
                elevatedCard: Color(hex: "193127"),
                primaryAccent: Color(hex: "10B981"),
                secondaryAccent: Color(hex: "A3E635"),
                emergencyAccent: Color(hex: "EF4444"),
                success: Color(hex: "22C55E"),
                warning: Color(hex: "F59E0B"),
                primaryText: Color(hex: "F7FEE7"),
                secondaryText: Color(hex: "A7F3D0"),
                mutedText: Color(hex: "6EE7B7"),
                preferredScheme: .dark
            )
        case "Clean Light":
            return ThemePalette(
                background: Color(hex: "F8FAFC"),
                card: Color(hex: "FFFFFF"),
                elevatedCard: Color(hex: "E2E8F0"),
                primaryAccent: Color(hex: "2563EB"),
                secondaryAccent: Color(hex: "14B8A6"),
                emergencyAccent: Color(hex: "DC2626"),
                success: Color(hex: "16A34A"),
                warning: Color(hex: "D97706"),
                primaryText: Color(hex: "0F172A"),
                secondaryText: Color(hex: "475569"),
                mutedText: Color(hex: "64748B"),
                preferredScheme: .light
            )
        default:
            return ThemePalette(
                background: Color(hex: "0B0F14"),
                card: Color(hex: "111827"),
                elevatedCard: Color(hex: "1F2937"),
                primaryAccent: Color(hex: "7C3AED"),
                secondaryAccent: Color(hex: "14B8A6"),
                emergencyAccent: Color(hex: "EF4444"),
                success: Color(hex: "22C55E"),
                warning: Color(hex: "F59E0B"),
                primaryText: Color(hex: "F9FAFB"),
                secondaryText: Color(hex: "9CA3AF"),
                mutedText: Color(hex: "6B7280"),
                preferredScheme: .dark
            )
        }
    }

    static var background: Color { palette.background }
    static var card: Color { palette.card }
    static var elevatedCard: Color { palette.elevatedCard }
    static var primaryAccent: Color { palette.primaryAccent }
    static var secondaryAccent: Color { palette.secondaryAccent }
    static var emergencyAccent: Color { palette.emergencyAccent }
    static var success: Color { palette.success }
    static var warning: Color { palette.warning }
    static var primaryText: Color { palette.primaryText }
    static var secondaryText: Color { palette.secondaryText }
    static var mutedText: Color { palette.mutedText }

    static var primaryGradient: LinearGradient {
        LinearGradient(
        colors: [primaryAccent, Color(hex: "5B21B6")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
        )
    }

    static var calmGradient: LinearGradient {
        LinearGradient(
            colors: [primaryAccent.opacity(0.85), secondaryAccent.opacity(0.75)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var emergencyGradient: LinearGradient {
        LinearGradient(
            colors: [emergencyAccent, Color(hex: "B91C1C")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [background, card.opacity(0.9), background],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct ThemePalette {
    let background: Color
    let card: Color
    let elevatedCard: Color
    let primaryAccent: Color
    let secondaryAccent: Color
    let emergencyAccent: Color
    let success: Color
    let warning: Color
    let primaryText: Color
    let secondaryText: Color
    let mutedText: Color
    let preferredScheme: ColorScheme
}

extension Color {
    init(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        cleaned = cleaned.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)

        let red = Double((rgb >> 16) & 0xFF) / 255.0
        let green = Double((rgb >> 8) & 0xFF) / 255.0
        let blue = Double(rgb & 0xFF) / 255.0

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }
}

extension View {
    func steadyScreenBackground() -> some View {
        background(
            SteadyTheme.backgroundGradient
                .ignoresSafeArea()
        )
        .preferredColorScheme(SteadyTheme.palette.preferredScheme)
    }
}
