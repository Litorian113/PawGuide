import SwiftUI

struct ConnectionView: View {
    let robot: Robot
    let onConnect: () -> Void

    private enum Phase: Int, CaseIterable {
        case finding
        case connecting
        case preparing
        case connected

        var label: String {
            switch self {
            case .finding: "Finding Mira…"
            case .connecting: "Connecting…"
            case .preparing: "Preparing your guide…"
            case .connected: "Connected to Mira"
            }
        }
    }

    @State private var phase: Phase = .finding

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            MiraAvatar(size: 120)
                .scaleEffect(phase == .connected ? 1 : 0.92)
                .animation(.spring(duration: 0.5), value: phase)

            if phase == .connected {
                connectedContent
            } else {
                VStack(spacing: 12) {
                    ProgressView()
                    Text(phase.label)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .contentTransition(.opacity)
                }
            }

            Spacer()

            if phase == .connected {
                PrimaryButton(title: "Tell Mira where to go", systemImage: "mic.fill") {
                    onConnect()
                }
                .padding(.horizontal)
                .padding(.bottom, 16)
            }
        }
        .navigationTitle("Connecting")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
        .task {
            for step in Phase.allCases {
                withAnimation { phase = step }
                if step == .connected {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    break
                }
                try? await Task.sleep(for: .seconds(0.9))
            }
        }
    }

    private var connectedContent: some View {
        VStack(spacing: 16) {
            Text("Connected to \(robot.name)")
                .font(.title2)
                .fontWeight(.bold)

            VStack(spacing: 8) {
                infoRow("Robot", "\(robot.name) · \(robot.id)")
                infoRow("Model", robot.model)
                infoRow("Location", "\(robot.terminal) · \(robot.currentLocation)")
                infoRow("Languages", robot.supportedLanguages.joined(separator: ", "))
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)

            HStack(spacing: 10) {
                StatusBadge(text: "Available", systemImage: "checkmark.circle.fill")
                StatusBadge(text: "Battery \(robot.batteryLevel)%", color: .blue, systemImage: "battery.75percent")
            }
        }
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}

#Preview {
    NavigationStack {
        ConnectionView(robot: .mira) {}
    }
}
