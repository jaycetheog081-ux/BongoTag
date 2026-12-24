import Foundation
import AVFoundation

/// Tiny procedural audio synth. No audio assets are shipped: every melody and
/// glitch is generated as PCM WAV at runtime.
final class SoundSynth {
    static let shared = SoundSynth()
    private var player: AVAudioPlayer?
    private var currentKey = ""

    private init() {}

    func play(_ key: String, volume: Float = 0.55, force: Bool = false) {
        if !force && currentKey == key && (player?.isPlaying ?? false) { return }
        stop()
        guard let data = Self.wavData(for: key) else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
        do {
            let p = try AVAudioPlayer(data: data)
            p.numberOfLoops = (key == "ban" || key == "bot") ? 0 : -1
            p.volume = volume
            p.prepareToPlay()
            p.play()
            player = p
            currentKey = key
        } catch {
            // Audio is optional; the game still works if playback is blocked.
        }
    }

    func stop() {
        player?.stop()
        player = nil
        currentKey = ""
    }

    private struct Note {
        let freq: Double
        let dur: Double
    }

    private static func wavData(for key: String) -> Data? {
        let sr = 22050.0
        let c4 = 261.63, d4 = 293.66, e4 = 329.63, f4 = 349.23, g4 = 392.0, a4 = 440.0, b4 = 493.88, c5 = 523.25
        var samples: [Int16] = []
        var rng: UInt64 = 0x12345678

        func nextNoise() -> Double {
            rng = rng &* 6364136223846793005 &+ 1442695040888963407
            return Double((rng >> 33) & 0xFFFFFF) / Double(0x7FFFFF) - 1.0
        }
        func appendSamples(_ ns: [Double]) {
            for v in ns {
                let clamped = max(-1.0, min(1.0, v))
                samples.append(Int16(clamped * 22000.0))
            }
        }
        func appendTone(_ notes: [Note], square: Bool, vibrato: Bool, noiseMix: Double = 0.0, volume: Double = 0.42) {
            var phase = 0.0
            for note in notes {
                let n = max(1, Int(note.dur * sr))
                for i in 0..<n {
                    let t = Double(i) / sr
                    let env = min(1.0, Double(i) / 160.0) * min(1.0, Double(n - i) / 420.0)
                    let f = note.freq * (vibrato ? (1.0 + 0.010 * sin(2 * .pi * 5.2 * t)) : 1.0)
                    phase += 2 * .pi * f / sr
                    var v: Double
                    if square {
                        v = sin(phase) + 0.35 * sin(phase * 2) + 0.15 * sin(phase * 3)
                        v = v > 0 ? 0.85 : -0.85
                        v *= 0.60
                    } else {
                        v = sin(phase) * 0.6 + sin(phase * 2) * 0.12
                    }
                    if noiseMix > 0 { v = v * (1 - noiseMix) + nextNoise() * noiseMix }
                    samples.append(Int16(max(-1, min(1, v * env * volume)) * 22000.0))
                }
            }
        }
        func appendSilence(_ seconds: Double) {
            let n = Int(seconds * sr)
            if n > 0 { samples.append(contentsOf: [Int16](repeating: 0, count: n)) }
        }

        switch key {
        case "daisy", "happy":
            // Public-domain "Daisy Bell" melody, synthesized in a music-box voice.
            let base: [Note] = [
                Note(freq: e4, dur: 0.32), Note(freq: e4, dur: 0.32),
                Note(freq: g4, dur: 0.32), Note(freq: g4, dur: 0.32),
                Note(freq: a4, dur: 0.32), Note(freq: a4, dur: 0.32), Note(freq: g4, dur: 0.62),
                Note(freq: e4, dur: 0.32), Note(freq: e4, dur: 0.32),
                Note(freq: d4, dur: 0.32), Note(freq: d4, dur: 0.32), Note(freq: c4, dur: 0.78),
                Note(freq: g4, dur: 0.32), Note(freq: g4, dur: 0.32),
                Note(freq: e4, dur: 0.32), Note(freq: e4, dur: 0.32),
                Note(freq: d4, dur: 0.32), Note(freq: d4, dur: 0.32), Note(freq: c4, dur: 0.78)
            ]
            if key == "daisy" {
                let transpose: [Note] = base.map { Note(freq: $0.freq * 1.0, dur: $0.dur) }
                appendTone(transpose, square: true, vibrato: true, volume: 0.34)
            } else {
                let higher: [Note] = base.map { Note(freq: $0.freq * 1.5, dur: $0.dur * 1.15) }
                appendTone(higher, square: false, vibrato: true, volume: 0.30)
            }
        case "pbbv":
            for i in 0..<24000 {
                let t = Double(i) / sr
                let gate = (Int(t * 11) % 3 == 0) ? 1.0 : 0.35
                let drone = sin(2 * .pi * (52 + 3 * sin(2 * .pi * 0.7 * t)) * t) * 0.45
                let noise = nextNoise() * 0.35 * gate
                let crackle = (Int(t * 30) % 7 == 0) ? nextNoise() * 0.5 : 0.0
                sampleTo(&samples, (drone + noise + crackle) * 0.5, i: i, n: 24000)
            }
        case "run":
            let seq: [Note] = [
                Note(freq: 146.83, dur: 0.18), Note(freq: 174.61, dur: 0.18), Note(freq: 196.0, dur: 0.18),
                Note(freq: 220.0, dur: 0.18), Note(freq: 246.94, dur: 0.18), Note(freq: 293.66, dur: 0.18),
                Note(freq: 329.63, dur: 0.18), Note(freq: 392.0, dur: 0.18),
                Note(freq: 329.63, dur: 0.18), Note(freq: 293.66, dur: 0.18), Note(freq: 246.94, dur: 0.18),
                Note(freq: 220.0, dur: 0.18), Note(freq: 196.0, dur: 0.18), Note(freq: 174.61, dur: 0.18)
            ]
            appendTone(seq, square: true, vibrato: true, noiseMix: 0.12, volume: 0.36)
        case "bird":
            for _ in 0..<9 {
                let f0 = 1800 + Double(abs(Int(nextNoise() * 900))) + 500
                let f1 = f0 + 900
                let n = 2600
                for i in 0..<n {
                    let t = Double(i) / sr
                    let p = Double(i) / Double(n)
                    let f = f0 + (f1 - f0) * sin(.pi * p)
                    let env = sin(.pi * p)
                    let v = sin(2 * .pi * f * t) * env * 0.35
                    samples.append(Int16(max(-1, min(1, v)) * 22000))
                }
                appendSilence(0.10 + Double(abs(Int(nextNoise() * 60))) / 220.0)
            }
        case "seven", "unreal":
            let n = 52000
            for i in 0..<n {
                let t = Double(i) / sr
                let env = min(1.0, Double(i) / 500.0) * min(1.0, Double(n - i) / 900.0)
                let f = key == "seven" ? 61.7 + 9.0 * sin(2 * .pi * 0.9 * t) : 110 + 60 * sin(2 * .pi * 1.7 * t)
                var v = sin(2 * .pi * f * t) * 0.36
                if key == "unreal" { v += nextNoise() * 0.16 * (0.5 + 0.5 * sin(2 * .pi * 2.3 * t)) }
                if Int(t * 8) % 9 == 0 { v = 0 }
                samples.append(Int16(max(-1, min(1, v * env)) * 22000))
            }
        case "bot":
            for f in [880.0, 660.0, 990.0, 660.0] {
                let n = 3500
                for i in 0..<n {
                    let t = Double(i) / sr
                    let env = min(1.0, Double(i) / 80.0) * min(1.0, Double(n - i) / 220.0)
                    let v = (sin(2 * .pi * f * t) > 0 ? 0.25 : -0.25) * env
                    samples.append(Int16(max(-1, min(1, v)) * 22000))
                }
                appendSilence(0.06)
            }
        case "ban":
            let n = 26000
            for i in 0..<n {
                let t = Double(i) / sr
                let env = min(1.0, Double(i) / 80.0) * min(1.0, Double(n - i) / 1200.0)
                let noise = nextNoise()
                let boom = sin(2 * .pi * (90 - 50 * t) * t) * 0.6
                let gate = Int(t * 45) % 4 == 0 ? 0.0 : 1.0
                samples.append(Int16(max(-1, min(1, (noise * 0.5 + boom) * env * gate)) * 22000))
            }
        default:
            appendTone([Note(freq: a4, dur: 0.5)], square: false, vibrato: false)
        }

        // WAV header
        let dataSize = samples.count * 2
        var data = Data()
        data.append(contentsOf: Array("RIFF".utf8))
        appendLE32(&data, UInt32(36 + dataSize))
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        appendLE32(&data, 16)
        appendLE16(&data, 1)
        appendLE16(&data, 1)
        appendLE32(&data, UInt32(sr))
        appendLE32(&data, UInt32(sr) * 2)
        appendLE16(&data, 2)
        appendLE16(&data, 16)
        data.append(contentsOf: Array("data".utf8))
        appendLE32(&data, UInt32(dataSize))
        samples.withUnsafeBytes { raw in
            data.append(contentsOf: raw)
        }
        return data
    }

    private static func sampleTo(_ samples: inout [Int16], _ v: Double, i: Int, n: Int) {
        let env = min(1.0, Double(i) / 200.0) * min(1.0, Double(n - i) / 600.0)
        samples.append(Int16(max(-1, min(1, v * env)) * 22000))
    }

    private static func appendLE16(_ data: inout Data, _ v: UInt16) {
        data.append(UInt8(v & 0xFF))
        data.append(UInt8((v >> 8) & 0xFF))
    }

    private static func appendLE32(_ data: inout Data, _ v: UInt32) {
        data.append(UInt8(v & 0xFF))
        data.append(UInt8((v >> 8) & 0xFF))
        data.append(UInt8((v >> 16) & 0xFF))
        data.append(UInt8((v >> 24) & 0xFF))
    }
}
