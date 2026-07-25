import SwiftUI
import Observation

@MainActor
@Observable
final class AppState {
    enum Tab {
        case home
        case chat
        case scan
    }

    var selectedTab: Tab = .home

    /// Hidden while a sub-screen (booking step, connection screen) is pushed,
    /// so full-screen flows are never covered by the custom tab bar.
    var isTabBarHidden = false

    var bookings: [Booking] = []
    var connectedRobot: Robot?
    var guidance: GuidanceSession?

    var upcomingBooking: Booking? {
        bookings.sorted { $0.date < $1.date }.first
    }

    var isConnected: Bool { connectedRobot != nil }

    // MARK: - Booking

    func confirm(_ booking: Booking) {
        bookings.append(booking)
    }

    func cancelBooking(_ booking: Booking) {
        bookings.removeAll { $0.id == booking.id }
    }

    // MARK: - Deep links

    /// Handles pawguide://mira/<robot-id> (and https://pawguide.app/mira/<robot-id>)
    /// from QR codes scanned with the system camera: connect and open the chat.
    func handleDeepLink(_ url: URL) {
        guard let robot = Robot.from(qrCode: url.absoluteString) else { return }
        connect(to: robot)
    }

    // MARK: - Robot connection

    /// Registers the connection without leaving the current screen —
    /// used by the connection screen the moment the handshake completes.
    func register(_ robot: Robot) {
        connectedRobot = robot
    }

    func connect(to robot: Robot) {
        connectedRobot = robot
        selectedTab = .chat
    }

    func disconnect() {
        endGuidance()
        connectedRobot = nil
    }

    // MARK: - Guidance

    func startGuidance(to destination: Destination) {
        guard let robot = connectedRobot else { return }
        let session = GuidanceSession(destination: destination, robot: robot)
        guidance = session
        session.start()
    }

    func endGuidance() {
        guidance?.stop()
        guidance = nil
    }
}
