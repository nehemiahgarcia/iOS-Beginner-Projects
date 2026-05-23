import AVFoundation
import Combine
import Foundation
import SwiftUI

#if os(iOS)
import MediaPlayer
import UIKit
#endif

@MainActor
final class PlayerViewModel: ObservableObject {
    @Published var currentTrack: Track?
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var isPlaying = false
    @Published var errorMessage: String?
    @Published var queue: [Track] = MockSanctuaryData.tracks
    @Published var isLivingMeshPaused = false
    @Published var playerPresentationSignal = 0

    var progress: Double {
        get {
            guard duration > 0 else { return 0 }
            return min(max(currentTime / duration, 0), 1)
        }
        set {
            seek(to: newValue)
        }
    }

    private let player = AVPlayer()
    private var timeObserverToken: Any?
    private var itemStatusObservation: NSKeyValueObservation?
    private var itemDurationObservation: NSKeyValueObservation?
    private var endObserver: NSObjectProtocol?
    private var artworkTask: Task<Void, Never>?

    init() {
        configureAudioSession()
        configureRemoteCommandCenter()
        addPeriodicTimeObserver()
    }

    deinit {
        if let timeObserverToken {
            player.removeTimeObserver(timeObserverToken)
        }

        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }

        artworkTask?.cancel()
    }

    func play(track: Track) {
        guard let url = URL(string: track.audioURL), !track.audioURL.isEmpty else {
            currentTrack = track
            duration = track.duration
            currentTime = 0
            isPlaying = false
            errorMessage = "This track is missing a playable audio URL."
            updateNowPlayingInfo()
            return
        }

        errorMessage = nil
        currentTrack = track
        currentTime = 0
        duration = track.duration
        playerPresentationSignal += 1

        let item = AVPlayerItem(url: url)
        observe(item: item)
        player.replaceCurrentItem(with: item)
        player.play()
        isPlaying = true

        updateNowPlayingInfo()
        loadLockScreenArtwork(from: track.artworkURL)
    }

    func playRemoteURL(
        _ url: URL,
        title: String,
        artist: String,
        artworkURL: String = "",
        duration: TimeInterval = 0
    ) {
        let track = Track(
            title: title,
            artist: artist,
            artworkURL: artworkURL,
            audioURL: url.absoluteString,
            duration: duration,
            source: .iTunesPreview
        )

        play(track: track)
    }

    func togglePlayback() {
        isPlaying ? pause() : resume()
    }

    func togglePlayPause() {
        togglePlayback()
    }

    func resume() {
        guard player.currentItem != nil else {
            if let firstTrack = queue.first {
                play(track: firstTrack)
            }
            return
        }

        player.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    func play() {
        resume()
    }

    func pause() {
        player.pause()
        isPlaying = false
        updateNowPlayingInfo()
    }

    func seek(to progress: Double) {
        guard duration > 0 else { return }
        seek(toTime: duration * min(max(progress, 0), 1))
    }

    func seek(toTime seconds: TimeInterval) {
        let clampedSeconds = max(seconds, 0)
        let time = CMTime(seconds: clampedSeconds, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.currentTime = clampedSeconds
                self?.updateNowPlayingInfo()
            }
        }
    }

    func playNext() {
        guard !queue.isEmpty else {
            pause()
            seek(toTime: 0)
            return
        }

        let nextTrack = queue.removeFirst()
        play(track: nextTrack)
    }

    func playPrevious() {
        if currentTime > 5 {
            seek(toTime: 0)
        } else if let firstTrack = MockSanctuaryData.tracks.first {
            play(track: firstTrack)
        }
    }

    func addToQueue(_ track: Track) {
        queue.append(track)
    }

    func moveQueueItem(from source: IndexSet, to destination: Int) {
        queue.move(fromOffsets: source, toOffset: destination)
    }

    func stop() {
        resetPlayback()
    }

    func resetPlayback() {
        player.pause()
        player.replaceCurrentItem(with: nil)
        currentTrack = nil
        currentTime = 0
        duration = 0
        isPlaying = false
        errorMessage = nil
        updateNowPlayingInfo()
    }

    private func observe(item: AVPlayerItem) {
        itemStatusObservation = item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
            let status = item.status
            let seconds = item.duration.seconds
            let itemError = item.error?.localizedDescription

            Task { @MainActor [weak self] in
                guard let self else { return }

                switch status {
                case .readyToPlay:
                    self.duration = seconds.isFinite && seconds > 0
                        ? seconds
                        : self.currentTrack?.duration ?? 0
                    self.errorMessage = nil
                    self.updateNowPlayingInfo()
                case .failed:
                    self.isPlaying = false
                    self.errorMessage = itemError ?? "Unable to stream this track."
                    self.updateNowPlayingInfo()
                default:
                    break
                }
            }
        }

        itemDurationObservation = item.observe(\.duration, options: [.new]) { [weak self] item, _ in
            let seconds = item.duration.seconds

            Task { @MainActor [weak self] in
                guard let self else { return }

                if seconds.isFinite, seconds > 0 {
                    self.duration = seconds
                    self.updateNowPlayingInfo()
                }
            }
        }

        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playNext()
            }
        }
    }

    private func addPeriodicTimeObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            let seconds = time.seconds

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.currentTime = seconds.isFinite ? seconds : 0
                self.isPlaying = self.player.timeControlStatus == .playing
                self.updateNowPlayingInfo()
            }
        }
    }

    private func configureAudioSession() {
        #if os(iOS)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            UIApplication.shared.beginReceivingRemoteControlEvents()
        } catch {
            errorMessage = "Audio session setup failed: \(error.localizedDescription)"
        }
        #endif
    }

    private func configureRemoteCommandCenter() {
        #if os(iOS)
        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.resume() }
            return .success
        }

        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.pause() }
            return .success
        }

        commandCenter.togglePlayPauseCommand.isEnabled = true
        commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.togglePlayback() }
            return .success
        }

        commandCenter.nextTrackCommand.isEnabled = true
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.playNext() }
            return .success
        }

        commandCenter.previousTrackCommand.isEnabled = true
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in self?.playPrevious() }
            return .success
        }

        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }

            Task { @MainActor [weak self] in self?.seek(toTime: event.positionTime) }
            return .success
        }
        #endif
    }

    private func updateNowPlayingInfo(artwork: Any? = nil) {
        #if os(iOS)
        guard let currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: currentTrack.title,
            MPMediaItemPropertyArtist: currentTrack.artist,
            MPMediaItemPropertyAlbumTitle: currentTrack.sourceName,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]

        if let artwork {
            info[MPMediaItemPropertyArtwork] = artwork
        } else if let existingArtwork = MPNowPlayingInfoCenter.default().nowPlayingInfo?[MPMediaItemPropertyArtwork] {
            info[MPMediaItemPropertyArtwork] = existingArtwork
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        #endif
    }

    private func loadLockScreenArtwork(from urlString: String) {
        #if os(iOS)
        artworkTask?.cancel()

        guard let url = URL(string: urlString), !urlString.isEmpty else {
            updateNowPlayingInfo()
            return
        }

        artworkTask = Task { [weak self] in
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                guard !Task.isCancelled, let image = UIImage(data: data) else { return }
                let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }

                await MainActor.run {
                    self?.updateNowPlayingInfo(artwork: artwork)
                }
            } catch {
                await MainActor.run {
                    self?.updateNowPlayingInfo()
                }
            }
        }
        #endif
    }
}
