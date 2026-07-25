import SwiftUI

/// Center tab: chat with Mira (text + voice), ChatGPT-style.
/// Active once a robot is connected (via QR scan or demo connect);
/// otherwise shows a connect prompt.
struct ChatView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = ChatViewModel()
    @State private var speech = SpeechService()
    @State private var voice = VoiceOutputService()
    @State private var inputText = ""

    /// K9-PO-style mission note injected into every brain call so Mira
    /// knows which phase she's in (onboarding / en route / arrival).
    private var missionStatus: String {
        if let guidance = appState.guidance {
            if guidance.didArrive {
                return "Phase: ARRIVAL at \(guidance.destination.name). Announce it and set action to complete_mission."
            }
            return "Phase: EN ROUTE — guiding the traveler to \(guidance.destination.name). About \(guidance.remainingMinutes) minutes of walking left. Keep the small talk going; only mention progress occasionally. Do not complete the mission yet."
        }
        return "No active mission. Phase: ONBOARDING — find out where the traveler needs to go, then start a mission."
    }

    var body: some View {
        NavigationStack {
            Group {
                if let robot = appState.connectedRobot {
                    chatContent(robot: robot)
                } else {
                    notConnectedContent
                }
            }
            .navigationTitle("Mira")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .tabBar)
            .toolbar {
                if appState.isConnected {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            voice.isEnabled.toggle()
                            if !voice.isEnabled { voice.stop() }
                        } label: {
                            Image(systemName: voice.isEnabled ? "speaker.wave.2.fill" : "speaker.slash")
                        }
                        .accessibilityLabel(voice.isEnabled ? "Mute Mira's voice" : "Unmute Mira's voice")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(tr("chat.disconnect"), role: .destructive) {
                            appState.disconnect()
                            viewModel.reset()
                            voice.stop()
                        }
                        .font(.subheadline)
                    }
                }
            }
        }
    }

    // MARK: - Not connected

    private var notConnectedContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                MiraAvatar(size: 110)
                    .padding(.top, 40)

                Text(tr("chat.connectTitle"))
                    .font(.title3)
                    .fontWeight(.semibold)

                Text(tr("chat.connectText"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: 12) {
                    PrimaryButton(title: tr("chat.scanCTA"), systemImage: "qrcode.viewfinder") {
                        appState.selectedTab = .scan
                    }
                    SecondaryButton(title: tr("chat.demoCTA"), systemImage: "wand.and.stars") {
                        appState.connect(to: .mira)
                    }
                }
                .padding(.horizontal)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Chat

    private func chatContent(robot: Robot) -> some View {
        VStack(spacing: 0) {
            connectionBanner(robot: robot)

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            ChatBubble(message: message) { destination in
                                appState.startGuidance(to: destination)
                            }
                            .id(message.id)
                        }

                        if viewModel.isThinking {
                            HStack {
                                ProgressView()
                                Text(tr("chat.thinking"))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
                .onChange(of: viewModel.messages) { _, messages in
                    if let last = messages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            suggestionRow
            inputBar
        }
        .onAppear {
            viewModel.onMiraSpeech = { [weak voice] text in
                voice?.speak(text)
            }
            // Speak the greeting through the Bluetooth speaker on first connect.
            if let greeting = viewModel.greet(robot: robot) {
                voice.speak(greeting)
            }
        }
        .onChange(of: speech.transcript) { _, transcript in
            if !transcript.isEmpty {
                inputText = transcript
            }
        }
    }

    private func connectionBanner(robot: Robot) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(.green)
                .frame(width: 8, height: 8)
            Text("\(tr("chat.connectedTo")) \(robot.name) · \(robot.terminal)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            StatusBadge(
                text: viewModel.usesLiveBrain ? tr("chat.liveAI") : tr("chat.demoBrain"),
                color: viewModel.usesLiveBrain ? .purple : .secondary,
                systemImage: "brain"
            )
            StatusBadge(text: "\(robot.batteryLevel)%", color: .blue, systemImage: "battery.75percent")
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private var suggestionRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Destination.quickSuggestions) { destination in
                    Button {
                        viewModel.sendUserMessage("Take me to \(destination.name)", missionStatus: missionStatus)
                    } label: {
                        Label(destination.category.rawValue, systemImage: destination.category.systemImage)
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color.accentColor.opacity(0.12), in: Capsule())
                            .foregroundStyle(Color.accentColor)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 6)
    }

    private var inputBar: some View {
        VStack(spacing: 4) {
            if let error = speech.errorMessage {
                Text(error)
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }

            HStack(spacing: 10) {
                TextField(speech.isListening ? tr("chat.listening") : tr("chat.placeholder"),
                          text: $inputText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22))
                    .onSubmit(sendCurrentInput)

                Button {
                    if speech.isListening {
                        speech.stop()
                        sendCurrentInput()
                    } else {
                        speech.toggle()
                    }
                } label: {
                    Image(systemName: speech.isListening ? "waveform" : "mic.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(speech.isListening ? Color.red : Color.accentColor, in: Circle())
                        .symbolEffect(.variableColor.iterative, isActive: speech.isListening)
                }
                .accessibilityLabel(speech.isListening ? "Stop listening" : "Talk to Mira")

                if !inputText.isEmpty {
                    Button(action: sendCurrentInput) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.accentColor)
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func sendCurrentInput() {
        let text = inputText
        inputText = ""
        viewModel.sendUserMessage(text, missionStatus: missionStatus)
    }
}

private struct ChatBubble: View {
    let message: ChatMessage
    let onStartGuidance: (Destination) -> Void

    var body: some View {
        HStack {
            if message.role == .user { Spacer(minLength: 48) }

            VStack(alignment: .leading, spacing: 10) {
                Text(message.text)

                if case .startGuidance(let destination) = message.action {
                    Button {
                        onStartGuidance(destination)
                    } label: {
                        Label(tr("chat.startGuidance"), systemImage: "figure.walk")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.accentColor, in: Capsule())
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                message.role == .user
                    ? AnyShapeStyle(Color.accentColor)
                    : AnyShapeStyle(Color(.secondarySystemBackground)),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .foregroundStyle(message.role == .user ? .white : .primary)

            if message.role == .mira { Spacer(minLength: 48) }
        }
        .padding(.horizontal)
    }
}

#Preview {
    ChatView()
        .environment(AppState())
}
