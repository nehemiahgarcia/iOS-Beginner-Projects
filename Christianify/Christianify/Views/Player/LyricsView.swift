import SwiftUI

struct LyricsView: View {
    let track: Track

    private let lines = [
        "I lift my hands in quiet surrender",
        "Your light is faithful through the night",
        "Every breath becomes a prayer",
        "Every song returns to grace",
        "Here in stillness, I remember",
        "You are near and You are good"
    ]

    var body: some View {
        ZStack {
            AlbumArtView(track: track, size: 620)
                .blur(radius: 34)
                .opacity(0.34)
                .ignoresSafeArea()

            SanctuaryBackground()
                .opacity(0.72)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    SanctuaryScreenHeader(title: "Lyrics", subtitle: track.title)

                    VStack(alignment: .leading, spacing: 24) {
                        ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                            Text(line)
                                .font(.system(size: index == 2 ? 32 : 26, weight: .bold, design: .rounded))
                                .foregroundStyle(index == 2 ? .white : Color.white.opacity(0.30))
                                .lineSpacing(5)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.top, 32)
                }
                .padding(22)
            }
        }
    }
}
