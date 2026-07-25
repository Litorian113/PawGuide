import Foundation
import Observation

struct ChatMessage: Identifiable, Equatable {
    enum Role {
        case user
        case mira
    }

    enum Action: Equatable {
        case startGuidance(Destination)
    }

    let id = UUID()
    let role: Role
    let text: String
    var action: Action?
}

/// Mira's chat: uses the live Claude-powered brain (ported from the
/// K9-PO-Identidy project) when an API key is configured, and falls back
/// to a local keyword matcher for a fully offline demo.
@MainActor
@Observable
final class ChatViewModel {
    var messages: [ChatMessage] = []
    var isThinking = false

    var usesLiveBrain: Bool { MiraBrainService.isConfigured }

    /// Called with Mira's reply text so the view can speak it aloud.
    var onMiraSpeech: ((String) -> Void)?

    private var history: [MiraTurn] = []

    func sendUserMessage(_ text: String, missionStatus: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isThinking else { return }

        messages.append(ChatMessage(role: .user, text: trimmed))
        history.append(MiraTurn(role: "user", text: trimmed))
        isThinking = true

        Task {
            let reply = await self.generateReply(to: trimmed, missionStatus: missionStatus)
            self.history.append(MiraTurn(role: "assistant", text: reply.text))
            self.messages.append(reply)
            self.isThinking = false
            self.onMiraSpeech?(reply.text)
        }
    }

    /// Adds the greeting once and returns it so the view can speak it
    /// aloud (through the Bluetooth speaker). Returns nil on re-appear.
    @discardableResult
    func greet(robot: Robot) -> String? {
        guard messages.isEmpty else { return nil }
        let greeting = UserStore.shared.language == .zh
            ? "你好，我是Mira，你的PawGuide机器狗！汪！今天想去哪里？"
            : "Hi there! I'm Mira, your PawGuide robot dog. Woof! Where would you like to go today?"
        // UI only — the Claude API requires the first history turn to be
        // from the user, so the greeting never enters the API history.
        messages.append(ChatMessage(role: .mira, text: greeting))
        return greeting
    }

    func reset() {
        messages = []
        history = []
        isThinking = false
    }

    // MARK: - Reply generation

    private func generateReply(to text: String, missionStatus: String) async -> ChatMessage {
        // The profile language toggle decides Mira's reply language.
        let replyLanguage = UserStore.shared.language == .zh ? "Chinese (Simplified, 简体中文)" : "English"
        let status = missionStatus
            + " IMPORTANT: The traveler's selected app language is \(replyLanguage) — ALWAYS reply in \(replyLanguage), even if the traveler used another language."

        if MiraBrainService.isConfigured {
            do {
                let reply = try await MiraBrainService.ask(history: history, missionStatus: status)

                var action: ChatMessage.Action?
                if reply.action == .startMission,
                   let destination = Destination.samples.first(where: { $0.id == reply.destinationID }) {
                    action = .startGuidance(destination)
                }
                return ChatMessage(role: .mira, text: reply.speech, action: action)
            } catch {
                return ChatMessage(
                    role: .mira,
                    text: "Hmm, my antenna got tangled for a second — could you say that again? 🛰️"
                )
            }
        }

        // Offline demo brain
        try? await Task.sleep(for: .seconds(0.8))
        return localReply(to: text)
    }

    private func localReply(to text: String) -> ChatMessage {
        // Offline brain: answer in the selected app language.
        let isChinese = UserStore.shared.language == .zh

        if let destination = Destination.match(in: text) {
            let reply = isChinese
                ? "我可以带你去 \(destination.name)。\n\n步行大约 \(destination.walkingMinutes) 分钟（\(destination.distanceMeters) 米）。准备好就出发！"
                : "I can guide you to \(destination.name).\n\nEstimated walking time: \(destination.walkingMinutes) minutes (\(destination.distanceMeters) m). Ready when you are!"
            return ChatMessage(role: .mira, text: reply, action: .startGuidance(destination))
        }

        let lower = text.lowercased()
        if lower.contains("hello") || lower.contains("hi") || lower.contains("hey") || lower.contains("你好") {
            let reply = isChinese
                ? "你好！告诉我你想去哪里——比如「带我去值机」或「我要去A12登机口」。"
                : "Hello! Tell me where you need to go — for example \"Take me to check-in\" or \"I need to go to Gate A12\"."
            return ChatMessage(role: .mira, text: reply)
        }

        let fallback = isChinese
            ? "我还不知道那是哪里。🐶\n\n可以试试：\n• 「带我去值机」\n• 「带我去安检」\n• 「最近的洗手间在哪？」\n\n或者在下方选择一个目的地。"
            : "I'm not sure where that is yet. 🐶\n\nTry something like:\n• \"Take me to check-in\"\n• \"Guide me to security\"\n• \"Where is the nearest restroom?\"\n\nOr pick a destination below."
        return ChatMessage(role: .mira, text: fallback)
    }
}
