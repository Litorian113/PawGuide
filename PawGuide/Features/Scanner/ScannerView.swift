import SwiftUI
import AVFoundation

struct ScannerView: View {
    @Environment(AppState.self) private var appState
    @State private var cameraAuthorized: Bool?
    @State private var detectedRobot: Robot?
    @State private var invalidCode = false

    var body: some View {
        NavigationStack {
            Group {
                if appState.isConnected && detectedRobot == nil {
                    alreadyConnectedContent
                } else {
                    scannerContent
                }
            }
            .navigationDestination(item: $detectedRobot) { robot in
                ConnectionView(robot: robot) {
                    detectedRobot = nil
                    appState.selectedTab = .chat
                }
                .toolbar(.hidden, for: .tabBar)
            }
        }
    }

    // MARK: - Already connected

    private var alreadyConnectedContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                MiraAvatar(size: 100)
                    .padding(.top, 32)

                Text("\(tr("scan.connectedTitle")) \(appState.connectedRobot?.name ?? "Mira")")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)

                if let robot = appState.connectedRobot {
                    VStack(spacing: 8) {
                        infoRow(tr("conn.robot"), "\(robot.name) · \(robot.id)")
                        infoRow(tr("conn.location"), "\(robot.terminal) · \(robot.currentLocation)")
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

                    HStack(spacing: 10) {
                        StatusBadge(text: tr("prof.connected"), systemImage: "checkmark.circle.fill")
                        StatusBadge(text: "\(tr("conn.battery")) \(robot.batteryLevel)%", color: .blue, systemImage: "battery.75percent")
                    }
                }

                VStack(spacing: 12) {
                    PrimaryButton(title: tr("scan.openChat"), systemImage: "bubble.left.and.bubble.right.fill") {
                        appState.selectedTab = .chat
                    }
                    SecondaryButton(title: tr("scan.disconnectScan"), systemImage: "qrcode.viewfinder") {
                        appState.disconnect()
                    }
                }
                .padding(.top, 8)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(tr("scan.connectedNav"))
        .navigationBarTitleDisplayMode(.inline)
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

    // MARK: - Scanner

    private var scannerContent: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            cameraLayer

            VStack {
                Spacer()

                // Scanning frame
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 3, dash: [40, 18]))
                    .frame(width: 240, height: 240)
                    .overlay {
                        if invalidCode {
                            Text(tr("scan.invalid"))
                                .font(.caption)
                                .padding(8)
                                .background(.red.opacity(0.85), in: Capsule())
                                .foregroundStyle(.white)
                        }
                    }

                Text(tr("scan.instruction"))
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 20)

                Spacer()

                SecondaryButton(title: tr("scan.demo"), systemImage: "wand.and.stars") {
                    handleCode("https://pawguide.app/mira/mira-01")
                }
                .tint(.white)
                .padding(.horizontal, 40)
                .padding(.bottom, 16)
            }
        }
        .navigationTitle(tr("scan.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            await requestCameraAccess()
        }
    }

    @ViewBuilder
    private var cameraLayer: some View {
        switch cameraAuthorized {
        case .some(true):
            QRScannerRepresentable { code in
                handleCode(code)
            }
            .ignoresSafeArea()
        case .some(false):
            VStack(spacing: 12) {
                Image(systemName: "camera.fill")
                    .font(.largeTitle)
                Text(tr("scan.cameraNeeded"))
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 32)
        case .none:
            ProgressView()
                .tint(.white)
        }
    }

    private func requestCameraAccess() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraAuthorized = true
        case .notDetermined:
            cameraAuthorized = await AVCaptureDevice.requestAccess(for: .video)
        default:
            cameraAuthorized = false
        }
    }

    private func handleCode(_ code: String) {
        guard detectedRobot == nil else { return }

        if let robot = Robot.from(qrCode: code) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            invalidCode = false
            detectedRobot = robot
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            withAnimation { invalidCode = true }
            Task {
                try? await Task.sleep(for: .seconds(2))
                withAnimation { invalidCode = false }
            }
        }
    }
}

#Preview {
    ScannerView()
        .environment(AppState())
}
