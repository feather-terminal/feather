import Foundation

public struct WindowSnapshot: Codable, Equatable {
    public let id: UUID
    public let createdAt: Date
    public let tabSnapshotIds: [UUID]

    public init(id: UUID, createdAt: Date, tabSnapshotIds: [UUID]) {
        self.id = id
        self.createdAt = createdAt
        self.tabSnapshotIds = tabSnapshotIds
    }
}

public struct TabSnapshot: Codable, Equatable {
    public let id: UUID
    public let tabId: UUID
    public let name: String
    public let createdAt: Date
    public let lastActiveAt: Date?
    public let workingDirectory: String
    public let claudeSession: ClaudeSession?
    public let codexSession: CodexSession?

    public var agentSession: AgentSession? {
        if let codexSession { return .codex(codexSession) }
        return claudeSession.map(AgentSession.claude)
    }

    public init(
        id: UUID,
        tabId: UUID,
        name: String,
        createdAt: Date,
        lastActiveAt: Date?,
        workingDirectory: String,
        claudeSession: ClaudeSession?,
        codexSession: CodexSession? = nil
    ) {
        self.id = id
        self.tabId = tabId
        self.name = name
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt
        self.workingDirectory = workingDirectory
        self.claudeSession = claudeSession
        self.codexSession = codexSession
    }
}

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

public struct SnapshotReference: Equatable {
    public let id: UUID
    public let tabId: UUID?
    public let createdAt: Date
    public let fileURL: URL

    public init(id: UUID, tabId: UUID?, createdAt: Date, fileURL: URL) {
        self.id = id
        self.tabId = tabId
        self.createdAt = createdAt
        self.fileURL = fileURL
    }
}
