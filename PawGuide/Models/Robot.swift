import Foundation

struct Robot: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let model: String
    let airportCode: String
    let terminal: String
    let currentLocation: String
    let batteryLevel: Int
    let isAvailable: Bool
    let supportedLanguages: [String]
}

extension Robot {
    static let mira = Robot(
        id: "mira-01",
        name: "Mira",
        model: "Unitree Go2",
        airportCode: "HGH",
        terminal: "Terminal 4",
        currentLocation: "Entrance 3",
        batteryLevel: 87,
        isAvailable: true,
        supportedLanguages: ["English", "中文"]
    )

    /// Parses the permanent QR code attached to each robot.
    /// Expected format: https://pawguide.app/mira/mira-01
    static func from(qrCode: String) -> Robot? {
        guard let url = URL(string: qrCode),
              qrCode.lowercased().contains("pawguide"),
              let robotID = url.pathComponents.last,
              robotID.lowercased().hasPrefix("mira")
        else { return nil }

        return Robot(
            id: robotID,
            name: "Mira",
            model: mira.model,
            airportCode: mira.airportCode,
            terminal: mira.terminal,
            currentLocation: mira.currentLocation,
            batteryLevel: mira.batteryLevel,
            isAvailable: true,
            supportedLanguages: mira.supportedLanguages
        )
    }
}
