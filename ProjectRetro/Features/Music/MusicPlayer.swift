import AVFoundation
import Combine
import Foundation
import MediaPlayer

/// Local music playback backed by AVFoundation. The UI owns the track list;
/// this player keeps a simple queue and exposes transport state to SwiftUI.
public final class MusicPlayer: ObservableObject {
    @Published public private(set) var nowPlaying: Track?
    @Published public private(set) var isPlaying = false
    @Published public private(set) var currentTime: Double = 0
    @Published public private(set) var duration: Double = 0

    private var player: AVAudioPlayer?
    private var tracks: [Track] = []
    private var index = 0
    private var timer: Timer?

    public init() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    public func play(tracks: [Track], start index: Int) {
        stopInternal()
        guard tracks.indices.contains(index) else {
            nowPlaying = nil
            currentTime = 0
            duration = 0
            isPlaying = false
            updateNowPlayingInfo()
            return
        }
        self.tracks = tracks
        self.index = index
        load(track: tracks[index])
    }

    public func toggle() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTimer()
            updateNowPlayingInfo()
        } else {
            guard player.play() else {
                isPlaying = false
                return
            }
            isPlaying = true
            startTimer()
            updateNowPlayingInfo()
        }
    }

    public func playNext() {
        guard tracks.indices.contains(index + 1) else {
            stop()
            return
        }
        play(tracks: tracks, start: index + 1)
    }

    public func playPrevious() {
        if currentTime > 3 {
            player?.currentTime = 0
            currentTime = 0
            return
        }
        if index > 0 {
            play(tracks: tracks, start: index - 1)
        } else {
            player?.currentTime = 0
            currentTime = 0
        }
    }

    public func seek(to time: Double) {
        let target = max(0, min(time, max(duration, 0)))
        player?.currentTime = target
        currentTime = player?.currentTime ?? target
        updateNowPlayingInfo()
    }

    public func stop() {
        guard player != nil else {
            nowPlaying = nil
            currentTime = 0
            duration = 0
            isPlaying = false
            stopTimer()
            updateNowPlayingInfo()
            return
        }
        player?.stop()
        player?.currentTime = 0
        nowPlaying = nil
        currentTime = 0
        duration = 0
        isPlaying = false
        stopTimer()
        updateNowPlayingInfo()
    }

    private func load(track: Track) {
        nowPlaying = track
        currentTime = 0
        duration = 0
        isPlaying = false
        guard let audioPlayer = try? AVAudioPlayer(contentsOf: track.fileURL) else {
            updateNowPlayingInfo()
            return
        }
        player = audioPlayer
        duration = audioPlayer.duration
        audioPlayer.prepareToPlay()
        if audioPlayer.play() {
            isPlaying = true
            startTimer()
        }
        updateNowPlayingInfo()
    }

    private func stopInternal() {
        player?.stop()
        player?.currentTime = 0
        stopTimer()
    }

    private func startTimer() {
        stopTimer()
        let newTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self, let player else { return }
            self.currentTime = player.currentTime
            if player.duration > 0, player.currentTime >= player.duration - 0.05 {
                self.playNext()
            }
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateNowPlayingInfo() {
        let info: [String: Any] = [
            MPMediaItemPropertyTitle: nowPlaying?.title ?? "",
            MPMediaItemPropertyArtist: nowPlaying?.artist ?? "",
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1 : 0
        ]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}