import Foundation

struct Booking: Identifiable, Hashable {
    let id: UUID
    let code: String
    var airport: Airport
    var terminal: String
    var date: Date
    var arrivalMethod: ArrivalMethod
    var flightNumber: String
    var meetingPoint: String
    var journey: JourneyPreset
    var gate: String
    var language: String
    var preferences: Set<AssistancePreference>
    var robot: Robot

    static func randomCode() -> String {
        let letters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        let suffix = String((0..<4).compactMap { _ in letters.randomElement() })
        return "PG-\(suffix)"
    }
}

enum ArrivalMethod: String, CaseIterable, Identifiable, Hashable {
    case taxi = "Taxi or car"
    case metro = "Metro"
    case train = "Train"
    case shuttle = "Airport shuttle"
    case connectingFlight = "Connecting flight"
    case walking = "Walking"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .taxi: "car"
        case .metro: "lightrail"
        case .train: "tram"
        case .shuttle: "bus"
        case .connectingFlight: "airplane.arrival"
        case .walking: "figure.walk"
        }
    }

    /// Short label for compact selection tiles.
    var shortTitle: String {
        switch self {
        case .taxi: "Taxi / Car"
        case .metro: "Metro"
        case .train: "Train"
        case .shuttle: "Shuttle"
        case .connectingFlight: "Transfer"
        case .walking: "Walking"
        }
    }
}

enum JourneyPreset: String, CaseIterable, Identifiable, Hashable {
    case entranceToCheckIn = "Entrance to Check-in"
    case entranceToSecurity = "Entrance to Security"
    case entranceToGate = "Entrance to Gate"
    case checkInToGate = "Check-in to Gate"
    case securityToGate = "Security to Gate"
    case fullJourney = "Complete airport journey"

    var id: String { rawValue }

    /// The stages Mira walks through for this preset, shown in the summary.
    var stages: [String] {
        switch self {
        case .entranceToCheckIn: ["Entrance", "Check-in"]
        case .entranceToSecurity: ["Entrance", "Check-in", "Security"]
        case .entranceToGate: ["Entrance", "Check-in", "Security", "Gate"]
        case .checkInToGate: ["Check-in", "Security", "Gate"]
        case .securityToGate: ["Security", "Gate"]
        case .fullJourney: ["Entrance", "Check-in", "Baggage Drop", "Security", "Passport Control", "Gate"]
        }
    }

    var stageSummary: String { stages.joined(separator: " → ") }
}

enum AssistancePreference: String, CaseIterable, Identifiable, Hashable {
    case slowerWalking = "Slower walking speed"
    case stepFree = "Step-free route"
    case spokenInstructions = "Spoken instructions"
    case largeInterface = "Extra-large interface"
    case highContrast = "High-contrast interface"
    case frequentInstructions = "More frequent instructions"
    case extraTime = "Additional time between stops"
    case wheelchair = "Wheelchair-accessible route"
    case visualSupport = "Visual accessibility support"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .slowerWalking: "tortoise"
        case .stepFree: "figure.walk"
        case .spokenInstructions: "speaker.wave.2"
        case .largeInterface: "textformat.size"
        case .highContrast: "circle.lefthalf.filled"
        case .frequentInstructions: "bell"
        case .extraTime: "clock"
        case .wheelchair: "figure.roll"
        case .visualSupport: "eye"
        }
    }
}
