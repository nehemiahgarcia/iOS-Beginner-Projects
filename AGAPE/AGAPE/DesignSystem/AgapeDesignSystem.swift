import SwiftUI

enum AgapeColor {
    static let background = Color(hex: "050505")
    static let deepNavy = Color(hex: "08111F")
    static let surface = Color(hex: "101522")
    static let elevatedSurface = Color(hex: "171D2B")
    static let warmCream = Color(hex: "F4E8D0")
    static let mutedGold = Color(hex: "C8A96A")
    static let softGold = Color(hex: "E1C78F")
    static let mutedText = Color(hex: "A99F90")
    static let divider = Color.white.opacity(0.08)
}

enum AgapeSpacing {
    static let page: CGFloat = 22
    static let card: CGFloat = 18
    static let radius: CGFloat = 8
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double

        switch cleaned.count {
        case 8:
            red = Double((value >> 24) & 0xff) / 255
            green = Double((value >> 16) & 0xff) / 255
            blue = Double((value >> 8) & 0xff) / 255
            alpha = Double(value & 0xff) / 255
        default:
            red = Double((value >> 16) & 0xff) / 255
            green = Double((value >> 8) & 0xff) / 255
            blue = Double(value & 0xff) / 255
            alpha = 1
        }

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

extension Font {
    static func agapeTitle(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    static func agapeBody(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static func agapeCaption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
}

struct AgapeScreenModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(AgapeColor.warmCream)
            .background(AmbientBackground())
            .scrollContentBackground(.hidden)
            .toolbarBackground(AgapeColor.background.opacity(0.9), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

extension View {
    func agapeScreen() -> some View {
        modifier(AgapeScreenModifier())
    }

    func quietCardStyle() -> some View {
        padding(AgapeSpacing.card)
            .background(
                RoundedRectangle(cornerRadius: AgapeSpacing.radius, style: .continuous)
                    .fill(AgapeColor.surface.opacity(0.78))
                    .stroke(AgapeColor.divider)
            )
    }
}

struct AmbientBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AgapeColor.background, AgapeColor.deepNavy.opacity(0.88), AgapeColor.background],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [AgapeColor.mutedGold.opacity(0.16), .clear],
                center: .bottom,
                startRadius: 12,
                endRadius: 520
            )
            GeometryReader { proxy in
                Canvas { context, size in
                    for index in 0..<80 {
                        let x = CGFloat((index * 47) % Int(max(size.width, 1)))
                        let y = CGFloat((index * 89) % Int(max(size.height, 1)))
                        let rect = CGRect(x: x, y: y, width: 1, height: 1)
                        context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.07)))
                    }
                }
                .opacity(proxy.size.height > 0 ? 1 : 0)
            }
        }
        .ignoresSafeArea()
    }
}

struct SectionHeader: View {
    var title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.agapeTitle(22))
            if let subtitle {
                Text(subtitle)
                    .font(.agapeBody(13))
                    .foregroundStyle(AgapeColor.mutedText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct LoadingView: View {
    var text: String = "Gathering Scripture..."

    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .tint(AgapeColor.mutedGold)
            Text(text)
                .font(.agapeBody(14))
                .foregroundStyle(AgapeColor.mutedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmptyStateView: View {
    var title: String
    var message: String
    var systemImage: String = "book.closed"

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 30))
                .foregroundStyle(AgapeColor.mutedGold)
            Text(title)
                .font(.agapeTitle(22))
            Text(message)
                .font(.agapeBody(14))
                .foregroundStyle(AgapeColor.mutedText)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .quietCardStyle()
    }
}

