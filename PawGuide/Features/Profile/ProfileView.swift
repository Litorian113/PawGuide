import SwiftUI

/// Fourth tab: account management + connected devices (Mira robot,
/// the MINISO Bluetooth speaker on her back, and the Zilo ring).
struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @State private var savedFlash = false
    @FocusState private var fieldFocused: Bool

    var body: some View {
        @Bindable var user = appState.user

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    identityCard

                    SectionLabel(tr("prof.devices"))
                    VStack(spacing: 10) {
                        deviceRow(
                            icon: "pawprint.fill",
                            name: appState.connectedRobot.map { "\($0.name) · \($0.id)" } ?? "Mira",
                            detail: appState.connectedRobot.map { "\($0.terminal) · \($0.currentLocation)" }
                                ?? tr("prof.scanHint"),
                            isConnected: appState.isConnected,
                            trailing: appState.connectedRobot.map { "\($0.batteryLevel)%" }
                        )

                        deviceRow(
                            icon: "hifispeaker.fill",
                            name: appState.devices.bluetoothSpeakerName ?? "MINISO-BT2602",
                            detail: appState.devices.isSpeakerConnected
                                ? tr("prof.speakerOn")
                                : tr("prof.speakerOff"),
                            isConnected: appState.devices.isSpeakerConnected,
                            trailing: nil
                        )

                        deviceRow(
                            icon: "circle.circle",
                            name: "Zilo Ring",
                            detail: appState.ring.state == .connected
                                ? tr("prof.ringOn")
                                : tr("prof.ring"),
                            isConnected: appState.ring.state == .connected,
                            trailing: ringTrailing
                        )

                        deviceRow(
                            icon: "headphones",
                            name: appState.devices.headphonesName ?? tr("prof.headphones"),
                            detail: appState.devices.isHeadphonesConnected
                                ? tr("prof.headOn")
                                : tr("prof.headOff"),
                            isConnected: appState.devices.isHeadphonesConnected,
                            trailing: nil
                        )
                    }

                    audioOutputCard

                    SectionLabel(tr("prof.account"))
                    VStack(alignment: .leading, spacing: 14) {
                        fieldRow(label: tr("prof.first"), text: $user.firstName)
                        Divider()
                        fieldRow(label: tr("prof.last"), text: $user.lastName)
                        Divider()
                        fieldRow(label: tr("prof.email"), text: $user.email, keyboard: .emailAddress)

                        PrimaryButton(
                            title: savedFlash ? tr("prof.saved") : tr("prof.save"),
                            systemImage: savedFlash ? nil : "checkmark"
                        ) {
                            user.persist()
                            fieldFocused = false
                            savedFlash = true
                            Task {
                                try? await Task.sleep(for: .seconds(1.5))
                                savedFlash = false
                            }
                        }
                    }
                    .card()

                    SectionLabel(tr("prof.language"))
                    VStack(alignment: .leading, spacing: 10) {
                        Picker(tr("prof.language"), selection: $user.language) {
                            ForEach(AppLanguage.allCases) { language in
                                Text(language.displayName).tag(language)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: user.language) { _, _ in
                            user.persist()
                        }

                        Text(tr("prof.langHint"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .card()
                }
                .padding()
            }
            .background(PawTheme.backdrop.ignoresSafeArea())
            .environment(\.colorScheme, .dark)
            .tint(Color("AccentColor"))
            .navigationTitle(tr("prof.title"))
            .toolbarColorScheme(.dark, for: .navigationBar)
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                appState.devices.refresh()
            }
        }
    }

    /// Ring status: live BLE-ranged distance to the dog + battery.
    private var ringTrailing: String? {
        guard appState.ring.state == .connected else { return nil }
        var parts: [String] = []
        if let distance = appState.ring.estimatedDistance {
            parts.append(String(format: "≈%.1f m", distance))
        }
        if let battery = appState.ring.batteryPercent {
            parts.append("\(battery)%")
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// Native output picker: tap to route Mira's voice to headphones,
    /// the speaker box, or the phone.
    private var audioOutputCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "airplayaudio")
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 40, height: 40)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                Text(tr("prof.output"))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(tr("prof.outputHint"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            AudioRoutePicker()
                .frame(width: 44, height: 44)
        }
        .card(padding: 14)
    }

    private var identityCard: some View {
        HStack(spacing: 16) {
            Image("ProfileIcon")
                .resizable()
                .scaledToFill()
                .frame(width: 68, height: 68)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.accentColor.opacity(0.4), lineWidth: 2))

            VStack(alignment: .leading, spacing: 3) {
                Text(appState.user.fullName)
                    .font(.headline)
                Text(appState.user.email.isEmpty ? tr("prof.addDetails") : appState.user.email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .card()
    }

    private func deviceRow(
        icon: String,
        name: String,
        detail: String,
        isConnected: Bool,
        trailing: String?
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(isConnected ? Color.accentColor : .secondary)
                .frame(width: 40, height: 40)
                .background(
                    (isConnected ? Color.accentColor : Color.secondary).opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 12)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            if let trailing {
                Text(trailing)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 5) {
                Circle()
                    .fill(isConnected ? .green : Color(.systemGray3))
                    .frame(width: 8, height: 8)
                Text(isConnected ? tr("prof.connected") : tr("prof.offline"))
                    .font(.caption2)
                    .foregroundStyle(isConnected ? .green : .secondary)
            }
        }
        .card(padding: 14)
    }

    private func fieldRow(
        label: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField(label, text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .emailAddress ? .never : .words)
                .autocorrectionDisabled()
                .focused($fieldFocused)
        }
    }
}

#Preview {
    ProfileView()
        .environment(AppState())
}
