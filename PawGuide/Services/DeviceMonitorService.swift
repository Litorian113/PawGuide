import AVFoundation
import Observation

/// Watches the audio route for the devices around Mira: the Bluetooth
/// speaker that rides on her back (MINISO-BT2602) and any headphones
/// the traveler connects (wired or Bluetooth). Whatever is the active
/// route receives Mira's voice — chat and ring replies alike.
@MainActor
@Observable
final class DeviceMonitorService {

    /// Name of the connected speaker box (MINISO), if it is the active output.
    private(set) var bluetoothSpeakerName: String?

    /// Name of connected headphones (AirPods, wired, other BT), if active.
    private(set) var headphonesName: String?

    var isSpeakerConnected: Bool { bluetoothSpeakerName != nil }
    var isHeadphonesConnected: Bool { headphonesName != nil }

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
        let headphonePorts: [AVAudioSession.Port] = [.headphones, .headsetMic]

        var speaker: String?
        var headphones: String?

        for output in AVAudioSession.sharedInstance().currentRoute.outputs {
            if headphonePorts.contains(output.portType) {
                headphones = output.portName
            } else if bluetoothPorts.contains(output.portType) {
                // Same BT transport for the box and BT headphones —
                // tell them apart by name.
                let name = output.portName.uppercased()
                if name.contains("MINISO") || name.contains("BT2602") {
                    speaker = output.portName
                } else {
                    headphones = output.portName
                }
            }
        }

        bluetoothSpeakerName = speaker
        headphonesName = headphones
    }
}
