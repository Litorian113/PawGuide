import Foundation
import Observation

/// Motion-command bridge to the Unitree Go2.
///
/// The follow-distance logic (see `RingSessionService`) calls `hold()` when
/// the traveler drifts out of range and `resume()` once they catch up. In
/// the exhibition build the transport layer is stubbed — like all live
/// robot communication in this demo — and mirrors the pause state into the
/// in-app guidance session instead. In production these calls map 1:1 to
/// the Go2 sport-mode API (`StopMove` / `Move`) over WebRTC or DDS.
@MainActor
@Observable
final class RobotMotionController {

    static let shared = RobotMotionController()

    /// True while the dog is holding position waiting for the traveler.
    private(set) var isHolding = false

    private init() {}

    /// Stop in place and wait — the traveler fell behind.
    func hold() {
        guard !isHolding else { return }
        isHolding = true
        send("sport_mode/stop_move")
    }

    /// Traveler is back within follow range — continue the route.
    func resume() {
        guard isHolding else { return }
        isHolding = false
        send("sport_mode/continue")
    }

    /// Session over (ring docked back on its charger): return to the
    /// waiting spot at the terminal entrance for the next traveler.
    /// Maps to the X5 gateway's reviewed `home` command.
    func returnHome() {
        isHolding = false
        send("gateway/home")
    }

    private func send(_ command: String) {
        // TODO(production): dispatch over the Go2 control channel.
        print("RobotMotion: \(command)")
    }
}
