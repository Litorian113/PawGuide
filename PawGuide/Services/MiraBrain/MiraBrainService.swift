import Foundation

/// One turn of the Mira conversation, in Claude Messages API terms.
struct MiraTurn {
    let role: String // "user" | "assistant"
    let text: String
}

/// Structured reply from Mira's brain, ported from K9-PO-Identidy (claude.ts).
struct MiraReply: Decodable {
    enum Action: String, Decodable {
        case none
        case startMission = "start_mission"
        case completeMission = "complete_mission"
    }

    let speech: String
    let action: Action
    let destinationID: String

    enum CodingKeys: String, CodingKey {
        case speech
        case action
        case destinationID = "destination_id"
    }
}

enum MiraBrainError: Error {
    case notConfigured
    case httpError(Int, String)
    case refused
    case emptyReply
}

/// Calls the Claude API directly (Swift has no official Anthropic SDK, so this
/// uses the raw Messages HTTP API). The reply is constrained to a JSON schema
/// via structured outputs, so parsing never depends on prompt discipline.
enum MiraBrainService {

    static var isConfigured: Bool { MiraConfig.hasLiveBrain }

    private static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    /// The only destinations Mira can guide to — generated from the app's data
    /// so the model and the UI always agree.
    private static var locationCatalog: String {
        Destination.samples
            .map { "- id: \($0.id) | \($0.name) | \($0.category.rawValue) | ~\($0.walkingMinutes) min walk (\($0.distanceMeters) m)" }
            .joined(separator: "\n")
    }

    private static var systemPrompt: String {
        """
        \(MiraPersonality.systemPrompt)

        # Airport knowledge (the only destinations you can guide to)
        \(locationCatalog)

        # Output
        You always answer as JSON with:
        - "speech": what you say out loud (1-3 short conversational sentences, no markdown).
        - "action": "start_mission" when you have identified the traveler's destination and are setting off (ONBOARDING -> EN ROUTE, or switching destination); "complete_mission" only when the ARRIVAL note tells you you've arrived; otherwise "none".
        - "destination_id": the id from the airport knowledge when action is "start_mission", otherwise "none".
        """
    }

    private static var replySchema: [String: Any] {
        [
            "type": "object",
            "properties": [
                "speech": [
                    "type": "string",
                    "description": "What Mira says aloud. 1-3 short conversational sentences.",
                ],
                "action": [
                    "type": "string",
                    "enum": ["none", "start_mission", "complete_mission"],
                ],
                "destination_id": [
                    "type": "string",
                    "enum": Destination.samples.map(\.id) + ["none"],
                    "description": "Destination id when starting a mission, otherwise 'none'.",
                ],
            ],
            "required": ["speech", "action", "destination_id"],
            "additionalProperties": false,
        ]
    }

    /// Ask Mira for her next move.
    /// - Parameters:
    ///   - history: user/assistant turns so far (must end with a user turn)
    ///   - missionStatus: the current MISSION STATUS note, appended as a
    ///     mid-conversation system message so it never pollutes history.
    static func ask(history: [MiraTurn], missionStatus: String) async throws -> MiraReply {
        guard isConfigured else { throw MiraBrainError.notConfigured }

        var messages: [[String: Any]] = history.map { ["role": $0.role, "content": $0.text] }
        messages.append(["role": "system", "content": "MISSION STATUS: \(missionStatus)"])

        let body: [String: Any] = [
            "model": "claude-opus-5",
            "max_tokens": 1024,
            // Voice replies should be snappy — low effort keeps latency down.
            "output_config": [
                "effort": "low",
                "format": ["type": "json_schema", "schema": replySchema],
            ],
            "system": [
                [
                    "type": "text",
                    "text": systemPrompt,
                    "cache_control": ["type": "ephemeral"],
                ],
            ],
            "messages": messages,
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(MiraConfig.resolvedAPIKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw MiraBrainError.httpError(http.statusCode, String(data: data, encoding: .utf8) ?? "")
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw MiraBrainError.emptyReply
        }

        if json["stop_reason"] as? String == "refusal" {
            throw MiraBrainError.refused
        }

        guard let content = json["content"] as? [[String: Any]],
              let text = content.first(where: { $0["type"] as? String == "text" })?["text"] as? String,
              let replyData = text.data(using: .utf8)
        else {
            throw MiraBrainError.emptyReply
        }

        return try JSONDecoder().decode(MiraReply.self, from: replyData)
    }
}
