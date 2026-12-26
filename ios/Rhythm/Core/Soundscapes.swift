import AVFoundation
import Foundation
import SwiftUI

enum RhythmSound: String, CaseIterable, Identifiable {
    case silence, earth, rain
    var id: String { rawValue }
    var title: String {
        switch self {
        case .silence: "Silence"
        case .earth: "Earth · Brown noise"
        case .rain: "Still Rain · Soft noise"
        }
    }
}

/// Original deterministic, procedural audio. No third-party recordings or microphone access.
enum SoundscapeWave {
    static func make(_ sound: RhythmSound) -> Data {
        let rate = 22_050, frames = rate * 8, overlap = rate / 4
        var seed: UInt32 = 0x52485954
        var low: Float = 0
        var slow: Float = 0
        var samples = [Float]()
        samples.reserveCapacity(frames + overlap)
        for i in 0..<(frames + overlap) {
            seed = 1_664_525 &* seed &+ 1_013_904_223
            let noise = Float(Double(seed) / Double(UInt32.max) * 2 - 1)
            low = 0.96 * low + 0.04 * noise
            slow = 0.997 * slow + 0.003 * noise
            let variation = Float(0.8 + 0.2 * sin(2 * Double.pi * Double(i) / Double(frames)))
            let value: Float = sound == .earth ? low * 0.45 : (noise - slow) * 0.075 * variation
            samples.append(value)
        }
        // Crossfade the tail into the head, then repeat the fixed-length PCM buffer.
        for i in 0..<overlap {
            let mix = Float(i) / Float(overlap)
            samples[i] = samples[frames + i] * (1 - mix) + samples[i] * mix
        }
        var data = Data()
        func ascii(_ value: String) { data.append(contentsOf: value.utf8) }
        func le<T: FixedWidthInteger>(_ value: T) {
            var bytes = value.littleEndian
            withUnsafeBytes(of: &bytes) { data.append(contentsOf: $0) }
        }
        ascii("RIFF"); le(UInt32(36 + frames * 2)); ascii("WAVE")
        ascii("fmt "); le(UInt32(16)); le(UInt16(1)); le(UInt16(1))
        le(UInt32(rate)); le(UInt32(rate * 2)); le(UInt16(2)); le(UInt16(16))
        ascii("data"); le(UInt32(frames * 2))
        for sample in samples.prefix(frames) {
            le(Int16(max(-1, min(1, sample)) * Float(Int16.max)))
        }
        return data
    }
}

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
