import AVFoundation
import Speech
import Observation

/// Live voice-to-text with automatic English/Chinese detection: the same
/// microphone audio is fed to two recognizers (en-US and zh-CN) in
/// parallel, and the transcript that fits the spoken language wins.
/// The UI always offers a typed fallback, so failures are non-blocking.
@MainActor
@Observable
final class SpeechService {
    var transcript = ""
    /// "en" or "zh" — which recognizer currently wins.
    var detectedLanguage = "en"
    var isListening = false
    var errorMessage: String?

    private let enRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let zhRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
    private let audioEngine = AVAudioEngine()

    private var enRequest: SFSpeechAudioBufferRecognitionRequest?
    private var zhRequest: SFSpeechAudioBufferRecognitionRequest?
    private var enTask: SFSpeechRecognitionTask?
    private var zhTask: SFSpeechRecognitionTask?

    private var enTranscript = ""
    private var zhTranscript = ""

    func toggle() {
        if isListening {
            stop()
        } else {
            Task { await start() }
        }
    }

    func start() async {
        errorMessage = nil
        transcript = ""
        enTranscript = ""
        zhTranscript = ""

        let speechStatus = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        guard speechStatus == .authorized else {
            errorMessage = "Speech recognition is not allowed. You can type instead."
            return
        }

        guard await AVAudioApplication.requestRecordPermission() else {
            errorMessage = "Microphone access is not allowed. You can type instead."
            return
        }

        guard let enRecognizer, enRecognizer.isAvailable else {
            errorMessage = "Speech recognition is unavailable right now. You can type instead."
            return
        }

        do {
            try startEngine()
            isListening = true
        } catch {
            errorMessage = "Could not start the microphone. You can type instead."
        }
    }

    private func startEngine() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(
            .playAndRecord,
            mode: .measurement,
            options: [.duckOthers, .defaultToSpeaker, .allowBluetoothA2DP]
        )
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let enRequest = SFSpeechAudioBufferRecognitionRequest()
        enRequest.shouldReportPartialResults = true
        self.enRequest = enRequest

        let zhAvailable = zhRecognizer?.isAvailable == true
        let zhRequest: SFSpeechAudioBufferRecognitionRequest? = zhAvailable
            ? SFSpeechAudioBufferRecognitionRequest()
            : nil
        zhRequest?.shouldReportPartialResults = true
        self.zhRequest = zhRequest

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.enRequest?.append(buffer)
            self?.zhRequest?.append(buffer)
        }
        audioEngine.prepare()
        try audioEngine.start()

        enTask = enRecognizer?.recognitionTask(with: enRequest) { [weak self] result, error in
            Task { @MainActor in
                guard let self else { return }
                if let result {
                    self.enTranscript = result.bestTranscription.formattedString
                    self.updateBestTranscript()
                }
                if error != nil || result?.isFinal == true {
                    self.stop()
                }
            }
        }

        if let zhRequest {
            zhTask = zhRecognizer?.recognitionTask(with: zhRequest) { [weak self] result, _ in
                Task { @MainActor in
                    guard let self else { return }
                    if let result {
                        self.zhTranscript = result.bestTranscription.formattedString
                        self.updateBestTranscript()
                    }
                }
            }
        }
    }

    /// Picks the transcript that matches the spoken language: Chinese
    /// speech produces many CJK characters on the zh recognizer while the
    /// English recognizer emits little; and vice versa.
    private func updateBestTranscript() {
        let cjkCount = zhTranscript.unicodeScalars.filter { (0x4E00...0x9FFF).contains($0.value) }.count
        let enWords = enTranscript.split(whereSeparator: \.isWhitespace).count

        if cjkCount >= 3 && Double(cjkCount) > Double(enWords) * 1.3 {
            transcript = zhTranscript
            detectedLanguage = "zh"
        } else {
            transcript = enTranscript
            detectedLanguage = "en"
        }
    }

    func stop() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        enRequest?.endAudio()
        zhRequest?.endAudio()
        enTask?.cancel()
        zhTask?.cancel()
        enRequest = nil
        zhRequest = nil
        enTask = nil
        zhTask = nil
        isListening = false
    }
}
