import Foundation

public struct ClaudeSession: Codable, Equatable {
    public let sessionId: String
    public let workingDirectory: String
    public let transcriptPath: String

    public init(sessionId: String, workingDirectory: String, transcriptPath: String) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
    }
}

public struct CodexSession: Codable, Equatable {
    public let sessionId: UUID
    public let workingDirectory: String
    public let transcriptPath: String

    public init(sessionId: UUID, workingDirectory: String, transcriptPath: String) {
        self.sessionId = sessionId
        self.workingDirectory = workingDirectory
        self.transcriptPath = transcriptPath
    }
}

public enum AgentSession: Equatable {
    case claude(ClaudeSession)
    case codex(CodexSession)

    public var claudeSession: ClaudeSession? {
        guard case .claude(let session) = self else { return nil }
        return session
    }

    public var codexSession: CodexSession? {
        guard case .codex(let session) = self else { return nil }
        return session
    }

    public var displayName: String {
        switch self {
        case .claude: "Claude"
        case .codex: "Codex"
        }
    }

    public var dedupeKey: String {
        switch self {
        case .claude(let session): "claude:\(session.sessionId)"
        case .codex(let session): "codex:\(session.sessionId.uuidString)"
        }
    }
}
