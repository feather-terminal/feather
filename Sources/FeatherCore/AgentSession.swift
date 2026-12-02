import Foundation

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

    public var resumeCommand: String {
        switch self {
        case .claude(let session):
            "cd \(Self.shellArgument(session.workingDirectory)) && claude --resume \(Self.shellArgument(session.sessionId)) --fork-session"
        case .codex(let session):
            "cd \(Self.shellArgument(session.workingDirectory)) && codex fork --no-daemon \(session.sessionId.uuidString.lowercased())"
        }
    }

    private static func shellArgument(_ value: String) -> String {
        let safeCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/_-.")
        if !value.isEmpty, value.unicodeScalars.allSatisfy({ safeCharacters.contains($0) }) {
            return value
        }
        return "'" + value.replacingOccurrences(of: "'", with: "'\"'\"'") + "'"
    }
}
