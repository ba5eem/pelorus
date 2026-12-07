import Foundation
import AVFoundation
import UIKit
import PelorusCore
#if canImport(CoreHaptics)
import CoreHaptics
#endif

/// 100% offline procedural maritime sound synthesizer using `AVAudioEngine`.
/// Generates warm ship foghorns, marimba docking triads, water ripples, yield whistles,
/// brass hawser latches, and whale calls in memory with zero external audio files.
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

        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            return
        }
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.40
        do {
            try engine.start()
            isStarted = true
        } catch {
            isStarted = false
        }
    }

    public func playWaterDroplet(pitchFactor: Double = 1.0) {
        guard !isMuted else { return }
        ensureEngineRunning()
        guard isStarted else { return }
        let baseHz = 587.33 * max(0.75, min(1.35, pitchFactor))
        if let buf = makeBuffer(duration: 0.14, generator: { _, t in
            let env = exp(-t * 26.0)
            let sweep = baseHz * (1.0 + 0.35 * (t / 0.14))
            return Float(sin(2.0 * .pi * sweep * t) * env) * 0.16
        }) {
            schedule(buf)
        }
    }

    public func play(_ event: SimulationAudioEvent) {
        guard !isMuted else { return }
        ensureEngineRunning()
        guard isStarted else { return }

        let buffer: AVAudioPCMBuffer?
        switch event {
        case .shipHorn(let hz):
            buffer = synthesizeHorn(fundamentalHz: hz, duration: 0.68)
            PelorusHapticsEngine.shared.playShipHornResonance()
        case .tugDoubleToot:
            buffer = synthesizeDoubleToot(baseHz: 392.0)
        case .yieldDoubleBlast(let hz):
            buffer = synthesizeDoubleToot(baseHz: max(165.0, hz * 1.25))
            PelorusHapticsEngine.shared.playWakeSplineTick(intensity: 0.45)
        case .discoveryChime:
            buffer = synthesizeArpeggio(notesHz: [523.25, 659.25, 783.99, 1046.50], noteDuration: 0.085)
        case .mooringSnap:
            // Townscaper-inspired crisp pop-pop-pop marimba triad on safe docking!
            buffer = synthesizeArpeggio(notesHz: [440.0, 554.37, 659.25], noteDuration: 0.075)
            PelorusHapticsEngine.shared.playMooringSnap()
        case .towlineLatch:
            buffer = synthesizeArpeggio(notesHz: [783.99, 1174.66], noteDuration: 0.06)
            PelorusHapticsEngine.shared.playMooringSnap()
        case .rescueBell:
            buffer = synthesizeArpeggio(notesHz: [587.33, 880.0, 1174.66], noteDuration: 0.10)
            PelorusHapticsEngine.shared.playMooringSnap()
        case .ghostDissolveChime:
            buffer = synthesizeArpeggio(notesHz: [987.77, 1318.51, 1567.98], noteDuration: 0.07)
            PelorusHapticsEngine.shared.playBrassPelorusDetent()
        case .collisionWarningPing:
            buffer = synthesizeArpeggio(notesHz: [880.0, 659.25], noteDuration: 0.095)
            PelorusHapticsEngine.shared.playNearMissBell()
        case .fenderSoftBounce:
            buffer = makeBuffer(duration: 0.20) { _, t in
                let env = exp(-t * 14.0)
                let freq = 145.0 + 75.0 * sin(2.0 * .pi * 7.0 * t)
                return Float(sin(2.0 * .pi * freq * t) * env) * 0.24
            }
            PelorusHapticsEngine.shared.playFenderBounce()
        case .rewindTick:
            buffer = synthesizeArpeggio(notesHz: [880.0, 783.99, 659.25, 523.25], noteDuration: 0.055)
            PelorusHapticsEngine.shared.playBrassPelorusDetent()
        case .whaleSong:
            buffer = synthesizeWhaleGlide()
        case .radioSquelchError:
            buffer = synthesizeArpeggio(notesHz: [220.0, 185.0], noteDuration: 0.11)
        }

        if let buf = buffer {
            schedule(buf)
        }
    }

    private func schedule(_ buf: AVAudioPCMBuffer) {
        player.scheduleBuffer(buf, at: nil, options: [], completionHandler: nil)
        if !player.isPlaying {
            player.play()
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
            let attack = min(1.0, t / 0.08)
            let release = min(1.0, max(0.0, (duration - t) / 0.18))
            let env = Float(attack * release)
            let f1 = sin(2.0 * .pi * fundamentalHz * t)
            let f2 = 0.52 * sin(2.0 * .pi * (fundamentalHz * 1.498) * t)
            let f3 = 0.26 * sin(2.0 * .pi * (fundamentalHz * 2.0) * t)
            return Float(f1 + f2 + f3) * 0.27 * env
        }
    }

    private func synthesizeDoubleToot(baseHz: Double) -> AVAudioPCMBuffer? {
        let dur = 0.34
        return makeBuffer(duration: dur) { _, t in
            let active = (t < 0.12) || (t > 0.18 && t < 0.32)
            guard active else { return 0 }
            let s = sin(2.0 * .pi * baseHz * t) + 0.42 * sin(2.0 * .pi * (baseHz * 1.5) * t)
            return Float(s) * 0.21
        }
    }

    private func synthesizeArpeggio(notesHz: [Double], noteDuration: Double) -> AVAudioPCMBuffer? {
        let total = Double(notesHz.count) * noteDuration + 0.08
        return makeBuffer(duration: total) { _, t in
            let idx = min(notesHz.count - 1, max(0, Int(t / noteDuration)))
            let localT = t - Double(idx) * noteDuration
            let decay = exp(-localT * 12.0)
            let hz = notesHz[idx]
            let s = sin(2.0 * .pi * hz * localT) + 0.28 * sin(2.0 * .pi * hz * 2.0 * localT)
            return Float(s * decay) * 0.25
        }
    }

    private func synthesizeWhaleGlide() -> AVAudioPCMBuffer? {
        let dur = 0.85
        return makeBuffer(duration: dur) { _, t in
            let env = sin(.pi * (t / dur))
            let freq = 260.0 + 170.0 * sin(2.0 * .pi * 0.9 * t)
            return Float(sin(2.0 * .pi * freq * t) * env) * 0.23
        }
    }
}

// MARK: - Core Haptics Causal Grammar (`CHHapticEngine` + Apple HIG AR Suppression)

@MainActor
public final class PelorusHapticsEngine {
    public static let shared = PelorusHapticsEngine()

    public var isEnabled: Bool = true
    /// Per Apple HIG (Playing Haptics): automatically suppress haptics while AR camera tracking runs.
    public var isSuppressedForAR: Bool = false

    #if canImport(CoreHaptics)
    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool = false
    #endif

    private init() {
        #if canImport(CoreHaptics)
        supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        if supportsHaptics {
            engine = try? CHHapticEngine()
            engine?.isAutoShutdownEnabled = true
            try? engine?.start()
        }
        #endif
    }

    private var canFire: Bool {
        isEnabled && !isSuppressedForAR && !ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    public func playWakeSplineTick(intensity: Float = 0.24) {
        guard canFire else { return }
        fireTransient(intensity: intensity, sharpness: 0.38)
    }

    public func playBrassPelorusDetent() {
        guard canFire else { return }
        fireTransient(intensity: 0.36, sharpness: 0.90)
    }

    public func playMooringSnap() {
        guard canFire else { return }
        #if canImport(CoreHaptics)
        if supportsHaptics, let engine {
            let e1 = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.68),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.82)
                ],
                relativeTime: 0
            )
            let e2 = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.46),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.28)
                ],
                relativeTime: 0.055
            )
            playEvents([e1, e2], on: engine)
            return
        }
        #endif
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    public func playShipHornResonance() {
        guard canFire else { return }
        #if canImport(CoreHaptics)
        if supportsHaptics, let engine {
            let ev = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.45),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.14)
                ],
                relativeTime: 0,
                duration: 0.28
            )
            playEvents([ev], on: engine)
            return
        }
        #endif
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }

    public func playNearMissBell() {
        guard canFire else { return }
        #if canImport(CoreHaptics)
        if supportsHaptics, let engine {
            let e1 = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.55),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.65)
                ],
                relativeTime: 0
            )
            let e2 = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.55),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.65)
                ],
                relativeTime: 0.16
            )
            playEvents([e1, e2], on: engine)
            return
        }
        #endif
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    public func playFenderBounce() {
        guard canFire else { return }
        fireTransient(intensity: 0.42, sharpness: 0.15)
    }

    private func fireTransient(intensity: Float, sharpness: Float) {
        #if canImport(CoreHaptics)
        if supportsHaptics, let engine {
            let ev = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
                ],
                relativeTime: 0
            )
            playEvents([ev], on: engine)
            return
        }
        #endif
        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: CGFloat(intensity))
    }

    #if canImport(CoreHaptics)
    private func playEvents(_ events: [CHHapticEvent], on engine: CHHapticEngine) {
        do {
            try engine.start()
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // Gracefully ignore on Simulator or unsupported hardware
        }
    }
    #endif
}

// MARK: - 100% Offline Child-Friendly Read-Aloud Narrator (`AVSpeechSynthesizer`)

@MainActor
public final class OfflineReadAloudNarrator {
    public static let shared = OfflineReadAloudNarrator()
    private let synthesizer = AVSpeechSynthesizer()

    private init() {}

    public func speak(_ text: String) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.94
        utterance.pitchMultiplier = 1.04
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(utterance)
    }

    public func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }
}
