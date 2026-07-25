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

    // MARK: - Robot connection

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
