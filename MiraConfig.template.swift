// Template for the gitignored secrets file.
// Copy to: PawGuide/Services/MiraBrain/MiraConfig.swift and fill in your keys.

import Foundation

enum MiraConfig {
    /// Anthropic — Mira's brain (conversation).
    /// Overridable via the ANTHROPIC_API_KEY scheme environment variable.
    static let anthropicAPIKey = ""

    /// OpenAI — Mira's voice (text-to-speech). Leave empty to use the
    /// built-in iOS voice as fallback.
    static let openAIAPIKey = ""

    static var resolvedAPIKey: String {
        if let env = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"], !env.isEmpty {
            return env
        }
        return anthropicAPIKey
    }

    static var resolvedOpenAIKey: String {
        if let env = ProcessInfo.processInfo.environment["OPENAI_API_KEY"], !env.isEmpty {
            return env
        }
        return openAIAPIKey
    }

    static var hasLiveBrain: Bool { !resolvedAPIKey.isEmpty }
    static var hasOpenAIVoice: Bool { !resolvedOpenAIKey.isEmpty }
}
