import Foundation
import Observation

/// Drives the fake navigation for the demo: progress advances on a timer
/// so the journey completes in ~40 seconds regardless of real distance.
@MainActor
@Observable
final class GuidanceSession: Identifiable {
    let id = UUID()
    let destination: Destination
    let robot: Robot

    var progress: Double = 0
    var isPaused = false
    var didArrive = false

    private var timer: Timer?
    private let demoDurationSeconds: Double = 40

    init(destination: Destination, robot: Robot) {
        self.destination = destination
        self.robot = robot
    }

    var remainingMinutes: Int {
        max(0, Int((Double(destination.walkingMinutes) * (1 - progress)).rounded(.up)))
    }

    var remainingMeters: Int {
        max(0, Int(Double(destination.distanceMeters) * (1 - progress)))
    }

    var currentInstruction: String {
        if isPaused { return "Mira is waiting for you." }
        let steps = instructions
        let index = min(steps.count - 1, Int(progress * Double(steps.count)))
        return steps[index]
    }

    private var instructions: [String] {
        [
            "Follow Mira.",
            "Stay close to Mira.",
            "Turn right after the information desk.",
            "Mira will wait if you fall behind.",
            "\(destination.name) is just ahead.",
        ]
    }

    func start() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard !isPaused, !didArrive else { return }
        progress = min(1, progress + 0.1 / demoDurationSeconds)
        if progress >= 1 {
            didArrive = true
            timer?.invalidate()
        }
    }

    func togglePause() {
        isPaused.toggle()
    }

    /// Hidden demo control: jump straight to the arrival screen.
    func skipToArrival() {
        progress = 1
        didArrive = true
        timer?.invalidate()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }
}
