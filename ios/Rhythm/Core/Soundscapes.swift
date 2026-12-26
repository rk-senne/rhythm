import AVFoundation
import Foundation
import SwiftUI

@MainActor
final class SoundscapePlayer: ObservableObject {
    @Published private(set) var selection: RhythmSound = .silence
    @Published private(set) var error: String?
    private var player: AVAudioPlayer?
    private var ownsAudioSession = false

    func choose(_ sound: RhythmSound, volume: Double) {
        stop()
        error = nil
        guard sound != .silence else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            ownsAudioSession = true
            let next = try AVAudioPlayer(data: SoundscapeWave.make(sound))
            next.numberOfLoops = -1
            next.volume = 0
            guard next.play() else { throw PlaybackError.failed }
            player = next
            selection = sound
            next.setVolume(Float(max(0, min(1, volume))), fadeDuration: 0.4)
        } catch {
            stop()
            self.error = "Sound couldn’t start. Your focus timer is unaffected."
        }
    }

    func setVolume(_ volume: Double) {
        player?.setVolume(Float(max(0, min(1, volume))), fadeDuration: 0.15)
    }

    func stop() {
        player?.stop()
        player = nil
        selection = .silence
        if ownsAudioSession {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            ownsAudioSession = false
        }
    }

    private enum PlaybackError: Error { case failed }
}
