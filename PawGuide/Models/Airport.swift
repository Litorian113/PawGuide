import Foundation

struct Airport: Identifiable, Hashable {
    let name: String
    let city: String
    let code: String
    let flag: String
    let terminals: [String]
    /// Only fully supported airports have live Mira robots in the demo.
    let isFullySupported: Bool

    var id: String { code }
}

extension Airport {
    static let hangzhou = Airport(
        name: "Hangzhou Xiaoshan International Airport",
        city: "Hangzhou",
        code: "HGH",
        flag: "🇨🇳",
        terminals: ["Terminal 1", "Terminal 3", "Terminal 4"],
        isFullySupported: true
    )

    static let all: [Airport] = [
        .hangzhou,
        Airport(name: "Shanghai Pudong International Airport", city: "Shanghai", code: "PVG", flag: "🇨🇳",
                terminals: ["Terminal 1", "Terminal 2"], isFullySupported: false),
        Airport(name: "Beijing Capital International Airport", city: "Beijing", code: "PEK", flag: "🇨🇳",
                terminals: ["Terminal 2", "Terminal 3"], isFullySupported: false),
        Airport(name: "Singapore Changi Airport", city: "Singapore", code: "SIN", flag: "🇸🇬",
                terminals: ["Terminal 1", "Terminal 2", "Terminal 3", "Terminal 4"], isFullySupported: false),
        Airport(name: "Frankfurt Airport", city: "Frankfurt", code: "FRA", flag: "🇩🇪",
                terminals: ["Terminal 1", "Terminal 2"], isFullySupported: false),
        Airport(name: "Munich Airport", city: "Munich", code: "MUC", flag: "🇩🇪",
                terminals: ["Terminal 1", "Terminal 2"], isFullySupported: false),
    ]
}
