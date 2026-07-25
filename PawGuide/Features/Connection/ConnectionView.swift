import SwiftUI

struct ConnectionView: View {
    @Environment(AppState.self) private var appState

    let robot: Robot
    /// Called when the user taps through to the chat. The connection itself
    /// is registered automatically as soon as the handshake completes.
    let onOpenChat: () -> Void

    private enum Phase: Int, CaseIterable {
        case finding
        case connecting
        case preparing
        case connected

        @MainActor var label: String {
            switch self {
            case .finding: tr("conn.finding")
            case .connecting: tr("conn.connecting")
            case .preparing: tr("conn.preparing")
            case .connected: tr("conn.connected")
            }
        }
    }

    @State private var phase: Phase = .finding

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                MiraAvatar(size: 120)
                    .scaleEffect(phase == .connected ? 1 : 0.92)
                    .animation(.spring(duration: 0.5), value: phase)
                    .padding(.top, 48)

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
                    .padding(.top, 32)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if phase == .connected {
                PrimaryButton(title: tr("conn.tell"), systemImage: "mic.fill") {
                    onOpenChat()
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                .background(.bar)
            }
        }
        .navigationTitle(tr("conn.title"))
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
        .task {
            for step in Phase.allCases {
                withAnimation { phase = step }
                if step == .connected {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    // Register immediately — the chat and the paw button
                    // are live from this moment, no extra tap required.
                    appState.register(robot)
                    break
                }
                try? await Task.sleep(for: .seconds(0.9))
            }
        }
    }

    private var connectedContent: some View {
        VStack(spacing: 16) {
            Text("\(tr("chat.connectedTo")) \(robot.name)")
                .font(.title2)
                .fontWeight(.bold)

            VStack(spacing: 8) {
                infoRow(tr("conn.robot"), "\(robot.name) · \(robot.id)")
                infoRow(tr("conn.model"), robot.model)
                infoRow(tr("conn.location"), "\(robot.terminal) · \(robot.currentLocation)")
                infoRow(tr("conn.languages"), robot.supportedLanguages.joined(separator: ", "))
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)

            HStack(spacing: 10) {
                StatusBadge(text: tr("conn.available"), systemImage: "checkmark.circle.fill")
                StatusBadge(text: "\(tr("conn.battery")) \(robot.batteryLevel)%", color: .blue, systemImage: "battery.75percent")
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
    .environment(AppState())
}
