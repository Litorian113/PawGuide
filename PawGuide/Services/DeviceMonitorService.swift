import AVFoundation
import Observation

/// Watches the audio route for the Bluetooth speaker that rides on
/// Mira's back (MINISO-BT2602). Classic BT speakers are paired in the
/// iOS Settings app; once paired, they show up as the active audio
/// output route, which is what we detect here.
@MainActor
@Observable
final class DeviceMonitorService {

    /// Name of the currently connected Bluetooth audio output, if any
    /// (e.g. "MINISO-BT2602").
    private(set) var bluetoothSpeakerName: String?

    var isSpeakerConnected: Bool { bluetoothSpeakerName != nil }

    private var observer: NSObjectProtocol?

    init() {
        refresh()
        observer = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    func refresh() {
        let bluetoothPorts: [AVAudioSession.Port] = [.bluetoothA2DP, .bluetoothHFP, .bluetoothLE]
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
        bluetoothSpeakerName = outputs.first { bluetoothPorts.contains($0.portType) }?.portName
    }
}
