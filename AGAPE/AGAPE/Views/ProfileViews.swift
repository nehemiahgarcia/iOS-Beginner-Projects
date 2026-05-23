import SwiftUI

struct ProfileHomeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 16) {
                    Circle()
                        .stroke(AgapeColor.mutedGold, lineWidth: 1)
                        .frame(width: 74, height: 74)
                        .overlay(Image(systemName: "person").foregroundStyle(AgapeColor.mutedGold))
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Hello, beloved.")
                            .font(.agapeTitle(26))
                        Text("Your journey with God matters.")
                            .font(.agapeBody(13))
                            .foregroundStyle(AgapeColor.mutedText)
                    }
                }

                QuietCard {
                    HStack {
                        metric("Reflections", "42")
                        metric("Verses", "128")
                        metric("Days", "36")
                    }
                }

                profileLink("Appearance", icon: "paintpalette", destination: AppearanceSettingsView())
                profileLink("Notifications", icon: "bell", destination: NotificationSettingsView())
                profileLink("Downloaded Bibles", icon: "arrow.down.circle", destination: DownloadedBiblesView())
                profileLink("About AGAPE", icon: "info.circle", destination: AboutAgapeView())
                profileLink("Verse Sharing Studio", icon: "square.and.arrow.up", destination: VerseSharingStudioView())
                profileLink("Lock Screen Widget", icon: "iphone", destination: LockScreenWidgetConfigurationView())
                profileLink("Reading Insights", icon: "chart.xyaxis.line", destination: ReadingInsightsView())
                profileLink("Ambient Themes", icon: "moon.stars", destination: AmbientThemesView())
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Profile")
        .agapeScreen()
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.agapeTitle(24))
            Text(title)
                .font(.agapeCaption(10))
                .foregroundStyle(AgapeColor.mutedText)
        }
        .frame(maxWidth: .infinity)
    }

    private func profileLink<Destination: View>(_ title: String, icon: String, destination: Destination) -> some View {
        NavigationLink(destination: destination) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(AgapeColor.mutedGold)
                    .frame(width: 26)
                Text(title)
                    .font(.agapeBody(16))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AgapeColor.mutedText)
            }
            .quietCardStyle()
        }
        .buttonStyle(.plain)
    }
}

struct AppearanceSettingsView: View {
    @State private var theme = "Midnight"
    @State private var font = "Lora"
    @State private var textSize = 20.0
    @State private var lineHeight = 9.0
    @State private var ambient = 0.45
    @State private var goldAccent = true

    var body: some View {
        Form {
            Section("Theme") {
                Picker("Theme", selection: $theme) {
                    ForEach(["Midnight", "Navy", "Warm", "Paper"], id: \.self) { Text($0) }
                }
                Picker("Font", selection: $font) {
                    ForEach(["Lora", "Inter", "Serif", "Sans"], id: \.self) { Text($0) }
                }
            }
            Section("Reading") {
                Slider(value: $textSize, in: 16...30) { Text("Text Size") }
                Slider(value: $lineHeight, in: 4...16) { Text("Line Height") }
                Slider(value: $ambient, in: 0...1) { Text("Ambient Intensity") }
                Toggle("Gold Accent", isOn: $goldAccent)
            }
        }
        .navigationTitle("Appearance")
        .agapeScreen()
    }
}

struct NotificationSettingsView: View {
    @State private var daily = true
    @State private var weekly = true
    @State private var quietHours = true

    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("Daily Encouragement", isOn: $daily)
                Text("A quiet moment is waiting.")
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedText)
                Toggle("Weekly Reflection", isOn: $weekly)
                Text("Return to Scripture when you're ready.")
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedText)
                Toggle("Quiet Hours", isOn: $quietHours)
                Text("A gentle reflection for your evening.")
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedText)
            }
        }
        .navigationTitle("Notifications")
        .agapeScreen()
    }
}

struct DownloadedBiblesView: View {
    private let bibles = [
        ("ESV", "243 MB", true),
        ("NIV", "238 MB", false),
        ("NLT", "250 MB", false),
        ("ASND", "Unavailable in API", false)
    ]

    var body: some View {
        List {
            ForEach(bibles, id: \.0) { bible in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(bible.0)
                            .font(.agapeBody(16))
                        Text(bible.1)
                            .font(.agapeCaption(11))
                            .foregroundStyle(AgapeColor.mutedText)
                    }
                    Spacer()
                    Image(systemName: bible.2 ? "checkmark.circle.fill" : "arrow.down.circle")
                        .foregroundStyle(AgapeColor.mutedGold)
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
            }
            Text("Offline availability depends on translation licensing.")
                .font(.agapeCaption())
                .foregroundStyle(AgapeColor.mutedText)
                .listRowBackground(Color.clear)
        }
        .navigationTitle("Downloaded Bibles")
        .agapeScreen()
    }
}

struct AboutAgapeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("AGAPE")
                    .font(.agapeTitle(44))
                    .tracking(2)
                Text("God's love never fails.")
                    .font(.agapeBody(16))
                    .foregroundStyle(AgapeColor.mutedGold)
                Text("AGAPE is a place to slow down, sit with Scripture, and reconnect with Him.")
                    .font(.system(size: 23, design: .serif))
                    .lineSpacing(8)
                Text("Our mission is to create a quiet space for your heart to encounter God through Scripture.")
                    .font(.agapeBody(15))
                    .foregroundStyle(AgapeColor.mutedText)
                    .lineSpacing(6)
                Text("Version 1.0.0")
                    .font(.agapeCaption())
                    .foregroundStyle(AgapeColor.mutedText)
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("About AGAPE")
        .agapeScreen()
    }
}

struct VerseSharingStudioView: View {
    @State private var background = "Midnight"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(title: "Create Your Verse Card", subtitle: "Aesthetic export placeholder for v1.")
                VStack(alignment: .leading, spacing: 12) {
                    Text("Philippians 4:7")
                        .font(.agapeCaption())
                        .foregroundStyle(AgapeColor.mutedGold)
                    Text("And the peace of God, which transcends all understanding, will guard your hearts and your minds in Christ Jesus.")
                        .font(.agapeTitle(24))
                        .lineSpacing(7)
                }
                .frame(maxWidth: .infinity, minHeight: 210, alignment: .bottomLeading)
                .padding(24)
                .background(AgapeColor.elevatedSurface, in: RoundedRectangle(cornerRadius: 8))
                Picker("Background", selection: $background) {
                    ForEach(["Midnight", "Rain", "Dawn", "Library"], id: \.self) { Text($0) }
                }
                GoldButton(title: "Share", systemImage: "square.and.arrow.up") {}
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Verse Sharing Studio")
        .agapeScreen()
    }
}

struct LockScreenWidgetConfigurationView: View {
    @State private var style = "Minimal"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(title: "Verse Widget", subtitle: "WidgetKit extension placeholder.")
                QuietCard {
                    Text("And the peace of God, guard this quiet heart.")
                        .font(.agapeTitle(24))
                        .lineSpacing(7)
                        .frame(maxWidth: .infinity, minHeight: 140, alignment: .center)
                }
                Picker("Widget Style", selection: $style) {
                    ForEach(["Minimal", "Classic", "Photo"], id: \.self) { Text($0) }
                }
                .pickerStyle(.segmented)
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Widget Configuration")
        .agapeScreen()
    }
}

struct ReadingInsightsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(title: "This Month", subtitle: "Calm patterns, never streaks.")
                QuietCard {
                    HStack {
                        metric("Verses Read", "432")
                        metric("Reflections", "18")
                        metric("Time", "12h 36m")
                    }
                }
                QuietCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Emotional Trend")
                            .font(.agapeCaption())
                            .foregroundStyle(AgapeColor.mutedGold)
                        GeometryReader { proxy in
                            Path { path in
                                let width = proxy.size.width
                                let height = proxy.size.height
                                path.move(to: CGPoint(x: 0, y: height * 0.62))
                                for index in 1...12 {
                                    let x = width * CGFloat(index) / 12
                                    let y = height * (0.35 + CGFloat((index * 17) % 40) / 100)
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                            .stroke(AgapeColor.mutedGold, lineWidth: 2)
                        }
                        .frame(height: 150)
                    }
                }
                QuietCard {
                    Text("Common mood tags: peaceful, anxious, comforted, waiting")
                        .font(.agapeBody(15))
                        .foregroundStyle(AgapeColor.mutedText)
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Reading Insights")
        .agapeScreen()
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.agapeTitle(22))
            Text(title)
                .font(.agapeCaption(10))
                .foregroundStyle(AgapeColor.mutedText)
        }
        .frame(maxWidth: .infinity)
    }
}

struct AmbientThemesView: View {
    @State private var selected = "Midnight"
    @State private var sound = "Rain"
    private let themes = ["Midnight", "Rain", "Dawn", "Library", "Silence"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(title: "Ambient Themes", subtitle: "Visual atmosphere presets.")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(themes, id: \.self) { theme in
                            Button {
                                selected = theme
                            } label: {
                                VStack(alignment: .leading) {
                                    Spacer()
                                    Text(theme)
                                        .font(.agapeCaption())
                                }
                                .frame(width: 126, height: 170)
                                .padding(12)
                                .background(themeBackground(theme), in: RoundedRectangle(cornerRadius: 8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(selected == theme ? AgapeColor.mutedGold : AgapeColor.divider)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Picker("Ambient Sound", selection: $sound) {
                    ForEach(["Rain", "Silence", "Library"], id: \.self) { Text($0) }
                }
                HStack {
                    Spacer()
                    Button {} label: {
                        Image(systemName: "play.circle")
                            .font(.system(size: 54))
                            .foregroundStyle(AgapeColor.mutedGold)
                    }
                }
            }
            .padding(AgapeSpacing.page)
        }
        .navigationTitle("Ambient Themes")
        .agapeScreen()
    }

    private func themeBackground(_ theme: String) -> LinearGradient {
        switch theme {
        case "Dawn":
            return LinearGradient(colors: [AgapeColor.softGold.opacity(0.75), AgapeColor.deepNavy], startPoint: .top, endPoint: .bottom)
        case "Library":
            return LinearGradient(colors: [Color(hex: "2B2118"), AgapeColor.background], startPoint: .topLeading, endPoint: .bottomTrailing)
        case "Silence":
            return LinearGradient(colors: [Color.gray.opacity(0.35), AgapeColor.background], startPoint: .top, endPoint: .bottom)
        default:
            return LinearGradient(colors: [AgapeColor.deepNavy, AgapeColor.background], startPoint: .top, endPoint: .bottom)
        }
    }
}

