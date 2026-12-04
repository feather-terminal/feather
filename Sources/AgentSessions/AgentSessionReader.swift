import Foundation
import AgentModel

public protocol AgentSessionReading {
    func readAgentSession(belowShellProcessIdentifier processIdentifier: Int32, workingDirectory: String) -> AgentSession?
    func hasTranscript(for session: AgentSession) -> Bool
}

public final class AgentSessionReader: AgentSessionReading {
    private let claudeSessionReader: ClaudeSessionReading
    private let codexSessionReader: CodexSessionReading

    public init(claudeSessionReader: ClaudeSessionReading, codexSessionReader: CodexSessionReading) {
        self.claudeSessionReader = claudeSessionReader
        self.codexSessionReader = codexSessionReader
    }

    public func readAgentSession(
        belowShellProcessIdentifier processIdentifier: Int32,
        workingDirectory: String
    ) -> AgentSession? {
        let claude = claudeSessionReader.readClaudeSession(
            belowShellProcessIdentifier: processIdentifier, workingDirectory: workingDirectory
        ).map(AgentSession.claude)
        let codex = codexSessionReader.readCodexSession(
            belowShellProcessIdentifier: processIdentifier, workingDirectory: workingDirectory
        ).map(AgentSession.codex)
        guard claude == nil || codex == nil else { return nil }
        return claude ?? codex
    }

    public func hasTranscript(for session: AgentSession) -> Bool {
        switch session {
        case .claude(let session): claudeSessionReader.hasTranscript(for: session)
        case .codex(let session): codexSessionReader.hasTranscript(for: session)
        }
    }
}
