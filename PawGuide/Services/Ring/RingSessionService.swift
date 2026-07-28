import AVFoundation
import CoreBluetooth
import Foundation
import Observation
import Speech

/// Invisible ring-to-Mira pipeline, ported from the Recall/Mira app.
///
/// The Zilo ring pairs automatically in the background (BLE, Nordic UART
/// Service). Hold the ring's button and speak — the ring records, uploads
/// the Speex clip, and this service decodes it, transcribes it, asks
/// Mira's brain and speaks the answer through the Bluetooth box on the
/// dog. No UI anywhere; the Profile tab merely shows the connection dot.
@MainActor
@Observable
final class RingSessionService: NSObject {

    static let nusService = CBUUID(string: "6E400001-B5A3-F393-E0A9-E50E24DCCA9E")
    static let txCharUUID = CBUUID(string: "6E400003-B5A3-F393-E0A9-E50E24DCCA9E") // ring -> app
    static let rxCharUUID = CBUUID(string: "6E400002-B5A3-F393-E0A9-E50E24DCCA9E") // app -> ring

    enum State {
        case bluetoothOff, scanning, connecting, connected
    }

    var state: State = .bluetoothOff
    var batteryPercent: Int?
    var firmware = ""
    var isProcessingClip = false
    var isCharging = false

    // MARK: Follow distance (BLE ranging)

    /// Estimated ring distance in meters, derived from the smoothed BLE
    /// RSSI via a log-distance path-loss model (iBeacon-style ranging).
    var estimatedDistance: Double?
    /// False while the traveler has drifted beyond the follow limit.
    var travelerIsClose = true

    /// Mira holds position when the traveler falls further behind than this.
    static let followDistanceLimit: Double = 2.0
    /// …and resumes once they are back inside this radius (hysteresis gap
    /// so she doesn't stutter at the boundary).
    static let resumeDistance: Double = 1.5
    /// Calibrated RSSI at 1 m for the ring's radio.
    private static let txPowerAt1m: Double = -59
    /// Path-loss exponent for indoor/terminal environments.
    private static let pathLossExponent: Double = 2.2

    private var recentRSSI: [Int] = []
    private var farSamples = 0
    private var nearSamples = 0
    private var rssiTimer: Timer?

    /// Greet only once per "taken off the charger" event.
    private var didGreetSinceUnplug = false
    private var infoPollTimer: Timer?
    /// Cooldown so automatic triggers (connect + charging transition)
    /// can't stack into a double greeting.
    private var lastGreetingAt = Date.distantPast

    private weak var appState: AppState?
    private let voice = VoiceOutputService()

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var rxChar: CBCharacteristic?
    private let stream = RingPacketStream()

    // Clip reassembly
    private var clipBuffer = Data()
    private var clipFileIndex: UInt32?

    // Headless conversation with Mira's brain (separate from the chat tab).
    private var history: [MiraTurn] = []

    private static let knownRingKey = "pawguide.ring.identifier"

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func attach(_ appState: AppState) {
        self.appState = appState
    }

    // MARK: - Sending

    private func send(command: UInt16, body: Data = Data()) {
        guard let peripheral, let rxChar else { return }
        let packet = RingProtocol.encode(command: command, body: body)
        let mtu = max(20, peripheral.maximumWriteValueLength(for: .withoutResponse))
        var offset = 0
        while offset < packet.count {
            let end = min(offset + mtu, packet.count)
            peripheral.writeValue(packet.subdata(in: offset..<end), for: rxChar, type: .withoutResponse)
            offset = end
        }
    }

    // MARK: - Packet handling (v4 protocol)

    private func handle(_ packet: RingProtocol.Packet) {
        guard let command = RingProtocol.Command(rawValue: packet.command) else { return }
        switch command {
        case .systemInfoResponse:
            parseSystemInfo(packet.body)
        case .timeSyncRequest:
            answerTimeSync(packet.body)
        case .audioDataFrame:
            handleAudioFrame(packet.body)
        case .keyDoublePress:
            // Manual greeting trigger: double-click always works.
            triggerGreeting(auto: false)
        default:
            break
        }
    }

    private func parseSystemInfo(_ body: Data) {
        guard body.count >= 4, body.readBigEndianU16(at: 0) == 0 else { return }
        let fwLen = Int(body.readBigEndianU16(at: 2))
        var cursor = 4
        guard body.count >= cursor + fwLen else { return }
        firmware = String(
            data: body.subdata(
                in: body.index(body.startIndex, offsetBy: cursor)
                    ..< body.index(body.startIndex, offsetBy: cursor + fwLen)
            ),
            encoding: .utf8
        ) ?? ""
        cursor += fwLen
        cursor += 4 + 4 + 4 // system_time, storage_total, storage_available
        guard body.count >= cursor + 3 else { return }
        batteryPercent = Int(body.readBigEndianU16(at: cursor))

        // Charging-state transition: taking the ring off its charger is
        // the "traveler picked up the ring" moment → Mira greets them
        // through the speaker on the dog.
        let charging = body[body.index(body.startIndex, offsetBy: cursor + 2)] == 1
        print("RingSession: systemInfo battery=\(batteryPercent ?? -1)% charging=\(charging)")

        // The ring's charging state is the session switch:
        // lifted off the charger → the encounter starts (Mira greets);
        // docked back on it → the session ends and Mira returns to her
        // waiting spot at the terminal entrance.
        if isCharging && !charging && !didGreetSinceUnplug {
            didGreetSinceUnplug = true
            triggerGreeting(auto: true)
        }
        if !isCharging && charging {
            didGreetSinceUnplug = false
            print("RingSession: ring docked — session over, returning home")
            appState?.endGuidance()
            RobotMotionController.shared.returnHome()
        }
        isCharging = charging
    }

    // MARK: - Greeting trigger

    /// Spoken greeting from the dog. Fired by (1) a fresh BLE connection —
    /// the ring usually sleeps on its charger and only wakes/connects when
    /// picked up, (2) the charging→not-charging transition while staying
    /// connected, and (3) a double-click as the always-works manual trigger.
    private func triggerGreeting(auto: Bool) {
        if auto {
            guard Date().timeIntervalSince(lastGreetingAt) > 45 else { return }
        }
        guard !isProcessingClip else { return }
        lastGreetingAt = Date()
        print("RingSession: greeting triggered (auto=\(auto))")
        let greeting = UserStore.shared.language == .zh
            ? "你好，我是Mira，你的机场向导犬！按住戒指按键告诉我你想去哪里。"
            : "Hi, I'm Mira, your airport guide dog! Woof! Hold the ring button and tell me where you'd like to go."
        voice.speak(greeting)
    }

    /// Greet shortly after a fresh connection — taking the ring off the
    /// charger wakes it up, so "just connected & not charging" is our best
    /// signal for "the traveler picked up the ring".
    private func scheduleConnectionGreeting() {
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(1.5)) // let system info arrive first
            guard let self, self.state == .connected else { return }
            if !self.isCharging {
                self.triggerGreeting(auto: true)
            }
        }
    }

    // MARK: - Follow distance (ring ↔ dog ranging)

    /// Read the ring's RSSI once a second while connected. The reading is
    /// median-of-five smoothed before it enters the distance model, since
    /// single RSSI samples jump ±6 dB when the hand moves.
    private func startRSSIPolling() {
        rssiTimer?.invalidate()
        rssiTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.state == .connected else { return }
                self.peripheral?.readRSSI()
            }
        }
    }

    private func stopRSSIPolling() {
        rssiTimer?.invalidate()
        rssiTimer = nil
        recentRSSI.removeAll()
        farSamples = 0
        nearSamples = 0
        estimatedDistance = nil
        travelerIsClose = true
    }

    /// Log-distance path-loss model: d = 10^((P₁ₘ − RSSI) / (10·n)).
    /// Coarse by nature (bodies attenuate 2.4 GHz), but with smoothing and
    /// hysteresis it is reliable at the 2 m follow threshold.
    private func processRSSI(_ rssi: Int) {
        guard rssi < 0, rssi != 127 else { return } // 127 = invalid reading

        recentRSSI.append(rssi)
        if recentRSSI.count > 5 { recentRSSI.removeFirst() }
        let smoothed = Double(recentRSSI.sorted()[recentRSSI.count / 2]) // median

        let distance = pow(10, (Self.txPowerAt1m - smoothed) / (10 * Self.pathLossExponent))
        estimatedDistance = distance

        // Debounced state machine: 3 consecutive far samples to hold,
        // 2 consecutive near samples to resume.
        if distance > Self.followDistanceLimit {
            farSamples += 1
            nearSamples = 0
            if farSamples >= 3 && travelerIsClose {
                travelerIsClose = false
                travelerDriftedBehind(at: distance)
            }
        } else if distance < Self.resumeDistance {
            nearSamples += 1
            farSamples = 0
            if nearSamples >= 2 && !travelerIsClose {
                travelerIsClose = true
                travelerCaughtUp()
            }
        } else {
            // Inside the hysteresis band — keep the current state.
            farSamples = 0
            nearSamples = 0
        }
    }

    /// Traveler fell behind the follow limit: the dog holds position and,
    /// during active guidance, the route pauses until they catch up.
    private func travelerDriftedBehind(at distance: Double) {
        print(String(format: "RingSession: traveler out of range (%.1f m) — holding", distance))
        RobotMotionController.shared.hold()

        guard let guidance = appState?.guidance, !guidance.didArrive, !guidance.isPaused else { return }
        guidance.isPaused = true
        voice.speak(UserStore.shared.language == .zh
            ? "你落后了一点——我在这里等你。"
            : "You're a little behind — I'll wait right here for you.")
    }

    private func travelerCaughtUp() {
        print("RingSession: traveler back in range — resuming")
        RobotMotionController.shared.resume()

        guard let guidance = appState?.guidance, !guidance.didArrive, guidance.isPaused else { return }
        guidance.isPaused = false
        voice.speak(UserStore.shared.language == .zh
            ? "你来啦！我们继续走吧。"
            : "There you are! Let's keep going.")
    }

    /// Poll system info while connected so we see charging transitions
    /// and keep the battery reading fresh (every 5 seconds).
    private func startInfoPolling() {
        infoPollTimer?.invalidate()
        infoPollTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.state == .connected else { return }
                self.send(command: RingProtocol.Command.systemInfoRequest.rawValue)
            }
        }
    }

    private func stopInfoPolling() {
        infoPollTimer?.invalidate()
        infoPollTimer = nil
    }

    private func answerTimeSync(_ body: Data) {
        guard body.count >= 4 else { return }
        let requestTime = body.readBigEndianU32(at: 0)
        let now = UInt32(Date().timeIntervalSince1970)
        var reply = Data()
        reply.appendBigEndian(requestTime)
        reply.appendBigEndian(now)
        reply.appendBigEndian(now)
        send(command: RingProtocol.Command.timeSyncResponse.rawValue, body: reply)
    }

    private func handleAudioFrame(_ body: Data) {
        guard body.count >= 15, body.readBigEndianU16(at: 0) == 0 else { return }
        let fileIndex = body.readBigEndianU32(at: 2)
        let frameOffset = Int(body.readBigEndianU32(at: 6))
        let frameSize = Int(body.readBigEndianU32(at: 10))
        let isEnd = body[body.index(body.startIndex, offsetBy: 14)] == 1
        guard body.count >= 15 + frameSize else { return }
        let payload = body.subdata(
            in: body.index(body.startIndex, offsetBy: 15)
                ..< body.index(body.startIndex, offsetBy: 15 + frameSize)
        )

        if clipFileIndex == nil {
            clipFileIndex = fileIndex
            clipBuffer.removeAll(keepingCapacity: true)
        }
        guard clipFileIndex == fileIndex else { return }

        if frameOffset == clipBuffer.count {
            clipBuffer.append(payload)
        } else if frameOffset < clipBuffer.count {
            let newTail = frameOffset + payload.count - clipBuffer.count
            if newTail > 0 { clipBuffer.append(payload.suffix(newTail)) }
        } else {
            clipBuffer.append(payload)
        }

        if isEnd {
            let clip = clipBuffer
            clipFileIndex = nil
            clipBuffer = Data()
            processClip(clip)
        }
    }

    // MARK: - Clip → transcript → Mira → speaker

    private func processClip(_ clip: Data) {
        guard !isProcessingClip else { return }
        isProcessingClip = true
        let locale = UserStore.shared.language == .zh ? "zh-CN" : "en-US"

        Task {
            defer { isProcessingClip = false }
            do {
                let wavURL = try SpeexDecoder.writeTemporaryWav(from: clip)
                let text = try await Self.transcribeFile(at: wavURL, localeIdentifier: locale)
                try? FileManager.default.removeItem(at: wavURL)

                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else {
                    self.voice.speak(UserStore.shared.language == .zh
                        ? "没听清，请再按住戒指说一次。"
                        : "I didn't catch that — please hold the ring and try again.")
                    return
                }
                await self.respond(to: trimmed)
            } catch {
                print("RingSession: clip processing failed — \(error.localizedDescription)")
            }
        }
    }

    private func respond(to text: String) async {
        history.append(MiraTurn(role: "user", text: text))

        let replyLanguage = UserStore.shared.language == .zh ? "Chinese (Simplified, 简体中文)" : "English"
        let status = missionStatus()
            + " The traveler is speaking through a wearable voice ring and hears you through a speaker — keep replies to 1-2 short spoken sentences, no lists."
            + " IMPORTANT: ALWAYS reply in \(replyLanguage)."

        var replyText: String
        var destination: Destination?

        if MiraBrainService.isConfigured {
            do {
                let reply = try await MiraBrainService.ask(history: history, missionStatus: status)
                replyText = reply.speech
                if reply.action == .startMission {
                    destination = Destination.samples.first { $0.id == reply.destinationID }
                }
            } catch {
                replyText = UserStore.shared.language == .zh
                    ? "我的天线有点打结了，请再说一次。"
                    : "My antenna got tangled for a second — could you say that again?"
            }
        } else if let match = Destination.match(in: text) {
            destination = match
            replyText = UserStore.shared.language == .zh
                ? "好的，我带你去\(match.name)，步行大约\(match.walkingMinutes)分钟。跟我来！"
                : "Okay, I'll take you to \(match.name) — about \(match.walkingMinutes) minutes. Follow me!"
        } else {
            replyText = UserStore.shared.language == .zh
                ? "告诉我你想去哪里，比如值机、安检或登机口。"
                : "Tell me where you'd like to go — check-in, security, or your gate."
        }

        history.append(MiraTurn(role: "assistant", text: replyText))
        voice.speak(replyText)

        if let destination, let appState {
            appState.endGuidance()
            appState.startGuidance(to: destination)
        }
    }

    private func missionStatus() -> String {
        if let guidance = appState?.guidance {
            if guidance.didArrive {
                return "Phase: ARRIVAL at \(guidance.destination.name). Announce it and set action to complete_mission."
            }
            return "Phase: EN ROUTE — guiding the traveler to \(guidance.destination.name). About \(guidance.remainingMinutes) minutes of walking left. Do not complete the mission yet."
        }
        return "No active mission. Phase: ONBOARDING — find out where the traveler needs to go, then start a mission."
    }

    /// Transcribe a WAV file (decoded ring clip). On-device when possible.
    private nonisolated static func transcribeFile(at url: URL, localeIdentifier: String) async throws -> String {
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier))
        guard let recognizer, recognizer.isAvailable else {
            throw NSError(
                domain: "RingSession", code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Speech recognition unavailable for this language."]
            )
        }
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.shouldReportPartialResults = false
        if recognizer.supportsOnDeviceRecognition {
            request.requiresOnDeviceRecognition = true
        }

        final class ResumeGuard: @unchecked Sendable {
            private let lock = NSLock()
            private var resumed = false
            func once() -> Bool {
                lock.lock(); defer { lock.unlock() }
                if resumed { return false }
                resumed = true
                return true
            }
        }
        let guardBox = ResumeGuard()

        return try await withCheckedThrowingContinuation { continuation in
            recognizer.recognitionTask(with: request) { result, error in
                if let result, result.isFinal {
                    if guardBox.once() {
                        continuation.resume(returning: result.bestTranscription.formattedString)
                    }
                } else if let error {
                    if guardBox.once() {
                        continuation.resume(throwing: error)
                    }
                }
            }
        }
    }
}

// MARK: - CoreBluetooth delegates

extension RingSessionService: CBCentralManagerDelegate, CBPeripheralDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central.state == .poweredOn else {
            state = .bluetoothOff
            return
        }
        startScan()
    }

    /// Auto-pair: reconnect to the stored ring if known, otherwise adopt
    /// the first ring that appears (no pairing screen — fully invisible).
    private func startScan() {
        state = .scanning
        if let stored = UserDefaults.standard.string(forKey: Self.knownRingKey),
           let uuid = UUID(uuidString: stored),
           let known = central.retrievePeripherals(withIdentifiers: [uuid]).first {
            connect(known)
            return
        }
        central.scanForPeripherals(withServices: [Self.nusService])
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        if let stored = UserDefaults.standard.string(forKey: Self.knownRingKey) {
            guard peripheral.identifier.uuidString == stored else { return }
        } else {
            UserDefaults.standard.set(peripheral.identifier.uuidString, forKey: Self.knownRingKey)
        }
        central.stopScan()
        connect(peripheral)
    }

    private func connect(_ target: CBPeripheral) {
        state = .connecting
        peripheral = target
        target.delegate = self
        central.connect(target)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([Self.nusService])
    }

    func centralManager(
        _ central: CBCentralManager,
        didDisconnectPeripheral peripheral: CBPeripheral,
        error: Error?
    ) {
        batteryPercent = nil
        isCharging = false
        rxChar = nil
        stream.reset()
        clipFileIndex = nil
        clipBuffer.removeAll()
        stopInfoPolling()
        stopRSSIPolling()
        if central.state == .poweredOn { startScan() }
    }

    func centralManager(
        _ central: CBCentralManager,
        didFailToConnect peripheral: CBPeripheral,
        error: Error?
    ) {
        if central.state == .poweredOn { startScan() }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let service = peripheral.services?.first(where: { $0.uuid == Self.nusService }) else { return }
        peripheral.discoverCharacteristics([Self.txCharUUID, Self.rxCharUUID], for: service)
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        for characteristic in service.characteristics ?? [] {
            if characteristic.uuid == Self.txCharUUID {
                peripheral.setNotifyValue(true, for: characteristic)
            } else if characteristic.uuid == Self.rxCharUUID {
                rxChar = characteristic
            }
        }
        if rxChar != nil {
            state = .connected
            print("RingSession: connected to ring")
            send(command: RingProtocol.Command.systemInfoRequest.rawValue)
            startInfoPolling()
            startRSSIPolling()
            scheduleConnectionGreeting()
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) {
        guard error == nil else { return }
        processRSSI(RSSI.intValue)
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard characteristic.uuid == Self.txCharUUID, let value = characteristic.value else { return }
        for packet in stream.feed(value) {
            handle(packet)
        }
    }
}
