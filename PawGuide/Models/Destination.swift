import Foundation

struct Destination: Identifiable, Hashable {
    let id: String
    let name: String
    let category: Category
    let walkingMinutes: Int
    let distanceMeters: Int

    enum Category: String, CaseIterable {
        case checkIn = "Check-in"
        case baggage = "Baggage Drop"
        case security = "Security"
        case passport = "Passport Control"
        case gate = "Gate"
        case information = "Information"
        case restroom = "Restrooms"
        case lounge = "Lounge"
        case restaurant = "Restaurant"
        case exit = "Airport Exit"
        case train = "Train"
        case metro = "Metro"
        case taxi = "Taxi"

        var systemImage: String {
            switch self {
            case .checkIn: "person.text.rectangle"
            case .baggage: "suitcase.rolling"
            case .security: "checkmark.shield"
            case .passport: "person.crop.rectangle.stack"
            case .gate: "airplane.departure"
            case .information: "info.circle"
            case .restroom: "figure.dress.line.vertical.figure"
            case .lounge: "sofa"
            case .restaurant: "fork.knife"
            case .exit: "door.right.hand.open"
            case .train: "tram"
            case .metro: "lightrail"
            case .taxi: "car"
            }
        }
    }
}

extension Destination {
    static let samples: [Destination] = [
        Destination(id: "checkin", name: "Check-in Area D", category: .checkIn, walkingMinutes: 4, distanceMeters: 280),
        Destination(id: "baggage", name: "Baggage Drop B", category: .baggage, walkingMinutes: 5, distanceMeters: 350),
        Destination(id: "security", name: "Security Checkpoint 2", category: .security, walkingMinutes: 6, distanceMeters: 420),
        Destination(id: "passport", name: "Passport Control", category: .passport, walkingMinutes: 8, distanceMeters: 560),
        Destination(id: "gate", name: "Gate A12", category: .gate, walkingMinutes: 12, distanceMeters: 850),
        Destination(id: "information", name: "Information Desk", category: .information, walkingMinutes: 2, distanceMeters: 120),
        Destination(id: "restroom", name: "Restrooms (Level 1)", category: .restroom, walkingMinutes: 1, distanceMeters: 60),
        Destination(id: "lounge", name: "Sky Lounge", category: .lounge, walkingMinutes: 9, distanceMeters: 640),
        Destination(id: "restaurant", name: "Food Court", category: .restaurant, walkingMinutes: 7, distanceMeters: 480),
        Destination(id: "exit", name: "Airport Exit", category: .exit, walkingMinutes: 3, distanceMeters: 200),
        Destination(id: "train", name: "Train Station", category: .train, walkingMinutes: 10, distanceMeters: 700),
        Destination(id: "metro", name: "Metro Station", category: .metro, walkingMinutes: 8, distanceMeters: 540),
        Destination(id: "taxi", name: "Taxi Stand", category: .taxi, walkingMinutes: 4, distanceMeters: 260),
    ]

    static let quickSuggestions: [Destination] = [
        samples[0], // Check-in
        samples[2], // Security
        samples[4], // Gate
        samples[6], // Restrooms
    ]

    /// Very simple keyword matcher used to turn free text / voice
    /// transcripts into a destination. Good enough for the demo.
    static func match(in text: String) -> Destination? {
        let lower = text.lowercased()

        let keywordMap: [(keywords: [String], id: String)] = [
            (["check-in", "check in", "checkin", "值机", "办理登机"], "checkin"),
            (["baggage", "luggage", "bag drop", "行李"], "baggage"),
            (["security", "安检"], "security"),
            (["passport", "immigration", "border", "护照", "边检", "出入境"], "passport"),
            (["gate", "a12", "boarding", "登机口", "登机"], "gate"),
            (["information", "help desk", "info desk", "问询", "咨询"], "information"),
            (["restroom", "toilet", "bathroom", "washroom", "wc", "洗手间", "厕所", "卫生间"], "restroom"),
            (["lounge", "休息室", "贵宾厅"], "lounge"),
            (["restaurant", "food", "eat", "hungry", "coffee", "餐厅", "吃饭", "咖啡", "美食"], "restaurant"),
            (["exit", "leave", "way out", "出口", "离开"], "exit"),
            (["train", "火车", "高铁"], "train"),
            (["metro", "subway", "地铁"], "metro"),
            (["taxi", "cab", "出租车", "打车"], "taxi"),
        ]

        for entry in keywordMap where entry.keywords.contains(where: lower.contains) {
            return samples.first { $0.id == entry.id }
        }
        return nil
    }
}
