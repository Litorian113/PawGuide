import AVFoundation

/// Short synthesized indicator chimes for the invisible ring flow —
/// the only feedback the traveler gets besides Mira's voice. Tones are
/// generated in code (no asset files) and play through the current
/// audio route, i.e. the Bluetooth box on the dog when connected.
@MainActor
final class IndicatorSoundService {

    enum Sound: CaseIterable {
        /// Ring connected and ready.
        case connected
        /// Voice clip received from the ring — "I heard you, working on it".
        case received
        /// Mira's answer is ready (plays right before she speaks).
        case success
        /// Didn't understand / something went wrong.
        case error
    }

    private var players: [Sound: AVAudioPlayer] = [:]

    init() {
        for sound in Sound.allCases {
            let wav = Self.wavData(for: sound)
            if let player = try? AVAudioPlayer(data: wav) {
                player.prepareToPlay()
                players[sound] = player
            }
        }
    }

    func play(_ sound: Sound) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        guard let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }

    // MARK: - Tone synthesis

    private static let sampleRate = 16_000

    private static func wavData(for sound: Sound) -> Data {
        let notes: [(frequency: Double, duration: Double)]
        switch sound {
        case .connected: // ascending "hello" — A5 → E6
            notes = [(880.0, 0.09), (1318.5, 0.14)]
        case .received:  // single soft blip — C6
            notes = [(1046.5, 0.09)]
        case .success:   // quick up-chirp — E6 → A6
            notes = [(1318.5, 0.07), (1760.0, 0.11)]
        case .error:     // descending — E5 → A4
            notes = [(659.3, 0.11), (440.0, 0.16)]
        }
        return SpeexDecoder.wavData(fromPCM: pcm(for: notes))
    }

    private static func pcm(for notes: [(frequency: Double, duration: Double)]) -> Data {
        var data = Data()
        for note in notes {
            let sampleCount = Int(Double(sampleRate) * note.duration)
            for i in 0..<sampleCount {
                let t = Double(i) / Double(sampleRate)
                // Short attack + release envelope to avoid clicks.
                let attack = min(1.0, Double(i) / (Double(sampleRate) * 0.006))
                let release = min(1.0, Double(sampleCount - i) / (Double(sampleRate) * 0.03))
                let amplitude = 0.45 * attack * release
                let sample = sin(2.0 * .pi * note.frequency * t) * amplitude
                let value = Int16(max(-1.0, min(1.0, sample)) * 32767.0)
                data.append(UInt8(truncatingIfNeeded: value))
                data.append(UInt8(truncatingIfNeeded: value >> 8))
            }
            // 30 ms of silence between notes.
            data.append(Data(count: Int(Double(sampleRate) * 0.03) * 2))
        }
        return data
    }
}
