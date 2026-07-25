import AVFoundation
import Observation

/// Speaks Mira's replies aloud — the "voice" half of the K9-PO experience.
/// Uses OpenAI text-to-speech (the "nova" voice, same as the web project)
/// when a key is configured, and falls back to the built-in iOS voice with
/// a slightly higher pitch that reads as small-cute-robot-dog.
@MainActor
@Observable
final class VoiceOutputService {
    var isEnabled = true

    private let synthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVAudioPlayer?
    private var speakTask: Task<Void, Never>?

    func speak(_ text: String) {
        guard isEnabled, !text.isEmpty else { return }
        stop()
        activateAudioSession()

        if MiraConfig.hasOpenAIVoice {
            speakTask = Task {
                await self.speakWithOpenAI(text)
            }
        } else {
            speakWithSystemVoice(text)
        }
    }

    func stop() {
        speakTask?.cancel()
        speakTask = nil
        audioPlayer?.stop()
        audioPlayer = nil
        synthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - OpenAI TTS (ported from K9-PO-Identidy speech.ts)

    private func speakWithOpenAI(_ text: String) async {
        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/audio/speech")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(MiraConfig.resolvedOpenAIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": "gpt-4o-mini-tts",
            "voice": "nova",
            "input": text,
            "instructions": "Speak as Mira, a cute, upbeat, friendly robot dog helping travelers at an airport. Warm, bouncy, a little playful, clearly understandable. Speak in the language of the input text (English or Mandarin Chinese).",
            "response_format": "mp3",
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard !Task.isCancelled else { return }
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                speakWithSystemVoice(text)
                return
            }

            let player = try AVAudioPlayer(data: data)
            audioPlayer = player
            player.play()
        } catch {
            guard !Task.isCancelled else { return }
            speakWithSystemVoice(text)
        }
    }

    // MARK: - System voice fallback

    private func speakWithSystemVoice(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.pitchMultiplier = 1.3
        let isChinese = text.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
        utterance.voice = AVSpeechSynthesisVoice(language: isChinese ? "zh-CN" : "en-US")
        synthesizer.speak(utterance)
    }

    private func activateAudioSession() {
        // .playback routes to a connected Bluetooth speaker (the box on
        // Mira's back) automatically; falls back to the phone speaker.
        try? AVAudioSession.sharedInstance().setCategory(
            .playback,
            mode: .spokenAudio,
            options: [.duckOthers]
        )
        try? AVAudioSession.sharedInstance().setActive(true)
    }
}
