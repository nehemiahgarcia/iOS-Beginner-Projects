import SwiftUI

struct NowPlayingView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var audioEnvironment: PlayerViewModel
    @State private var meshPhase = false
    @State private var showingDeepAudio = false
    @State private var showingLyrics = false
    @State private var showingQueue = false

    private var track: Track {
        audioEnvironment.currentTrack ?? MockSanctuaryData.tracks[0]
    }

    var body: some View {
        ZStack {
            livingMesh

            VStack(spacing: 22) {
                HStack {
                    IconCircleButton(systemImage: "chevron.down", action: { dismiss() })

                    Spacer()

                    Text("Now Playing")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(SanctuaryTheme.textSecondary)

                    Spacer()

                    IconCircleButton(systemImage: "list.bullet", action: { showingQueue = true })
                }

                Spacer(minLength: 14)

                playerArtwork

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Text(track.sourceBadge)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .foregroundStyle(.white)
                            .background(track.source == .jamendo ? Color.green.opacity(0.22) : SanctuaryTheme.violet.opacity(0.30))
                            .clipShape(Capsule())

                        Text(track.sourceName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SanctuaryTheme.textSecondary)
                    }

                    Text(track.title)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)

                    Text(track.artist)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(SanctuaryTheme.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let errorMessage = audioEnvironment.errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SanctuaryTheme.gold)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassCard(cornerRadius: 14, strokeOpacity: 0.10)
                }

                progressSection

                HStack(spacing: 24) {
                    IconCircleButton(systemImage: "quote.bubble", size: 48, action: { showingLyrics = true })

                    Button {
                        audioEnvironment.togglePlayback()
                    } label: {
                        Image(systemName: audioEnvironment.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 30, weight: .bold))
                            .frame(width: 76, height: 76)
                            .foregroundStyle(.black)
                            .background(SanctuaryTheme.gold, in: Circle())
                            .shadow(color: SanctuaryTheme.gold.opacity(0.34), radius: 26, x: 0, y: 12)
                    }
                    .buttonStyle(.plain)

                    IconCircleButton(systemImage: "slider.vertical.3", size: 48, action: { showingDeepAudio = true })
                }

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .onAppear { meshPhase = true }
        .onReceive(NotificationCenter.default.publisher(for: didEnterBackgroundNotification)) { _ in
            audioEnvironment.isLivingMeshPaused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: willEnterForegroundNotification)) { _ in
            audioEnvironment.isLivingMeshPaused = false
        }
        .sheet(isPresented: $showingDeepAudio) {
            DeepAudioView()
                .presentationDetents([.fraction(0.76)])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingLyrics) {
            LyricsView(track: track)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingQueue) {
            QueueView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }

    private var progressSection: some View {
        VStack(spacing: 8) {
            Slider(value: Binding(
                get: { audioEnvironment.progress },
                set: { audioEnvironment.seek(to: $0) }
            ))
            .tint(SanctuaryTheme.gold)

            HStack {
                Text(formattedTime(audioEnvironment.currentTime))
                Spacer()
                Text(formattedTime(audioEnvironment.duration > 0 ? audioEnvironment.duration : track.duration))
            }
            .font(.system(.caption, design: .monospaced, weight: .semibold))
            .foregroundStyle(SanctuaryTheme.textSecondary)
        }
    }

    @ViewBuilder
    private var playerArtwork: some View {
        AlbumArtView(track: track, size: 300)
            .overlay {
                RoundedRectangle(cornerRadius: 72, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 0.75)
            }
            .shadow(color: SanctuaryTheme.gold.opacity(0.28), radius: 44, x: 0, y: 22)
    }

    private var livingMesh: some View {
        ZStack {
            LinearGradient(
                colors: [
                    SanctuaryTheme.background,
                    meshPhase && !audioEnvironment.isLivingMeshPaused ? SanctuaryTheme.violet.opacity(0.72) : SanctuaryTheme.blue.opacity(0.45),
                    meshPhase && !audioEnvironment.isLivingMeshPaused ? SanctuaryTheme.teal.opacity(0.55) : SanctuaryTheme.gold.opacity(0.30)
                ],
                startPoint: meshPhase ? .topLeading : .bottomLeading,
                endPoint: meshPhase ? .bottomTrailing : .topTrailing
            )

            RadialGradient(colors: [SanctuaryTheme.gold.opacity(0.32), .clear], center: .top, startRadius: 24, endRadius: 440)
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: meshPhase)
    }

    private var didEnterBackgroundNotification: Notification.Name {
        #if os(iOS)
        UIApplication.didEnterBackgroundNotification
        #else
        NSApplication.didResignActiveNotification
        #endif
    }

    private var willEnterForegroundNotification: Notification.Name {
        #if os(iOS)
        UIApplication.willEnterForegroundNotification
        #else
        NSApplication.didBecomeActiveNotification
        #endif
    }

    private func formattedTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let seconds = Int(seconds) % 60
        return "\(minutes):\(String(format: "%02d", seconds))"
    }
}
