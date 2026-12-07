import Foundation
import AVFoundation
import PelorusCore

/// 100% offline procedural maritime sound synthesizer using `AVAudioEngine`.
/// Generates warm ship foghorns, tugboat whistles, discovery bells, and whale calls
/// in memory with zero external audio assets and respectful `.ambient` mixing.
@MainActor
public final class MaritimeSoundEngine {
    public static let shared = MaritimeSoundEngine()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let sampleRate: Double = 44_100
    private var isStarted = false
    public var isMuted: Bool = false

    private init() {}

    private func ensureEngineRunning() {
        guard !isStarted else {
            if !engine.isRunning {
                try? engine.start()
            }
            return
        }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.42
        do {
            try engine.start()
            isStarted = true
        } catch {
            isStarted = false
        }
    }

    public func play(_ event: SimulationAudioEvent) {
        guard !isMuted else { return }
        ensureEngineRunning()
        guard isStarted else { return }

        let buffer: AVAudioPCMBuffer?
        switch event {
        case .shipHorn(let hz):
            buffer = synthesizeHorn(fundamentalHz: hz, duration: 0.72)
        case .tugDoubleToot:
            buffer = synthesizeDoubleToot()
        case .discoveryChime:
            buffer = synthesizeArpeggio(notesHz: [523.25, 659.25, 783.99, 1046.50], noteDuration: 0.09)
        case .rescueBell:
            buffer = synthesizeArpeggio(notesHz: [587.33, 880.0, 1174.66], noteDuration: 0.11)
        case .collisionWarningPing:
            buffer = synthesizeArpeggio(notesHz: [880.0, 622.25], noteDuration: 0.10)
        case .whaleSong:
            buffer = synthesizeWhaleGlide()
        case .radioSquelchError:
            buffer = synthesizeArpeggio(notesHz: [220.0, 185.0], noteDuration: 0.12)
        }

        if let buf = buffer {
            player.scheduleBuffer(buf, at: nil, options: [], completionHandler: nil)
            if !player.isPlaying {
                player.play()
            }
        }
    }

    private func makeBuffer(duration: Double, generator: (Int, Double) -> Float) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * duration)))
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = buffer.floatChannelData?[0] else {
            return nil
        }
        buffer.frameLength = frameCount
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            channel[i] = generator(i, t)
        }
        return buffer
    }

    private func synthesizeHorn(fundamentalHz: Double, duration: Double) -> AVAudioPCMBuffer? {
        makeBuffer(duration: duration) { _, t in
            let attack = min(1.0, t / 0.09)
            let release = min(1.0, max(0.0, (duration - t) / 0.18))
            let env = Float(attack * release)
            let f1 = sin(2.0 * .pi * fundamentalHz * t)
            let f2 = 0.52 * sin(2.0 * .pi * (fundamentalHz * 1.498) * t) // warm fifth
            let f3 = 0.28 * sin(2.0 * .pi * (fundamentalHz * 2.0) * t)
            return Float(f1 + f2 + f3) * 0.28 * env
        }
    }

    private func synthesizeDoubleToot() -> AVAudioPCMBuffer? {
        let dur = 0.36
        return makeBuffer(duration: dur) { _, t in
            let active = (t < 0.13) || (t > 0.19 && t < 0.34)
            guard active else { return 0 }
            let s = sin(2.0 * .pi * 349.23 * t) + 0.4 * sin(2.0 * .pi * 523.25 * t)
            return Float(s) * 0.22
        }
    }

    private func synthesizeArpeggio(notesHz: [Double], noteDuration: Double) -> AVAudioPCMBuffer? {
        let total = Double(notesHz.count) * noteDuration + 0.08
        return makeBuffer(duration: total) { _, t in
            let idx = min(notesHz.count - 1, max(0, Int(t / noteDuration)))
            let localT = t - Double(idx) * noteDuration
            let decay = exp(-localT * 11.0)
            let hz = notesHz[idx]
            let s = sin(2.0 * .pi * hz * localT) + 0.3 * sin(2.0 * .pi * hz * 2.0 * localT)
            return Float(s * decay) * 0.26
        }
    }

    private func synthesizeWhaleGlide() -> AVAudioPCMBuffer? {
        let dur = 0.85
        return makeBuffer(duration: dur) { _, t in
            let env = sin(.pi * (t / dur))
            let freq = 260.0 + 170.0 * sin(2.0 * .pi * 0.9 * t)
            let phase = 2.0 * .pi * freq * t
            return Float(sin(phase) * env) * 0.24
        }
    }
}
