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
    public let contentSnapshotId: UUID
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
        contentSnapshotId: UUID,
        workingDirectory: String,
        claudeSession: ClaudeSession?,
        codexSession: CodexSession? = nil
    ) {
        self.id = id
        self.tabId = tabId
        self.name = name
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt
        self.contentSnapshotId = contentSnapshotId
        self.workingDirectory = workingDirectory
        self.claudeSession = claudeSession
        self.codexSession = codexSession
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        tabId = try container.decode(UUID.self, forKey: .tabId)
        name = try container.decode(String.self, forKey: .name)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        lastActiveAt = try container.decodeIfPresent(Date.self, forKey: .lastActiveAt)
        contentSnapshotId = try container.decode(UUID.self, forKey: .contentSnapshotId)
        workingDirectory = try container.decodeIfPresent(String.self, forKey: .workingDirectory) ?? ""
        claudeSession = try container.decodeIfPresent(ClaudeSession.self, forKey: .claudeSession)
        codexSession = try container.decodeIfPresent(CodexSession.self, forKey: .codexSession)
    }
}

public struct TabContentSnapshot: Equatable {
    public let id: UUID
    public let tabId: UUID
    public let createdAt: Date
    public let terminalHistory: String

    public init(id: UUID, tabId: UUID, createdAt: Date, terminalHistory: String) {
        self.id = id
        self.tabId = tabId
        self.createdAt = createdAt
        self.terminalHistory = terminalHistory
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
