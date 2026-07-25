import Foundation
import Observation

enum BookingStep: Hashable {
    case airport
    case arrivalDetails
    case meetingPoint
    case journey
    case preferences
    case review
    case confirmation
}

@MainActor
@Observable
final class BookingDraft {
    var airport: Airport?
    var terminal: String = ""
    var date: Date = Calendar.current.date(byAdding: .hour, value: 2, to: .now) ?? .now
    var arrivalMethod: ArrivalMethod = .taxi
    var flightNumber: String = ""
    var airline: String = ""
    var meetingPoint: String = "Entrance 3"
    var journey: JourneyPreset = .fullJourney
    var gate: String = "Gate A12"
    var language: String = "English"
    var preferences: Set<AssistancePreference> = []

    var confirmedBooking: Booking?

    static let languages = ["English", "中文", "Deutsch", "Español", "Français"]

    var resolvedTerminal: String {
        if !terminal.isEmpty { return terminal }
        return airport?.terminals.last ?? "Terminal 1"
    }

    func build() -> Booking? {
        guard let airport else { return nil }
        return Booking(
            id: UUID(),
            code: Booking.randomCode(),
            airport: airport,
            terminal: resolvedTerminal,
            date: date,
            arrivalMethod: arrivalMethod,
            flightNumber: flightNumber,
            meetingPoint: meetingPoint,
            journey: journey,
            gate: gate,
            language: language,
            preferences: preferences,
            robot: .mira
        )
    }
}
