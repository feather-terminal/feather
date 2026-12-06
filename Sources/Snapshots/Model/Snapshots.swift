import Foundation
import AgentModel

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
    public let transcriptExistedWhenRecorded: Bool?

    public var agentSession: AgentSession? {
        if let codexSession { return .codex(codexSession) }
        return claudeSession.map(AgentSession.claude)
    }

    public var agentSessionNeverWroteTranscript: Bool {
        transcriptExistedWhenRecorded == false
    }

    public init(
        id: UUID,
        tabId: UUID,
        name: String,
        createdAt: Date,
        lastActiveAt: Date?,
        workingDirectory: String,
        claudeSession: ClaudeSession?,
        codexSession: CodexSession? = nil,
        transcriptExistedWhenRecorded: Bool? = nil
    ) {
        self.id = id
        self.tabId = tabId
        self.name = name
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt
        self.workingDirectory = workingDirectory
        self.claudeSession = claudeSession
        self.codexSession = codexSession
        self.transcriptExistedWhenRecorded = transcriptExistedWhenRecorded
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

enum SnapshotStoreError: Error, Equatable {
    case snapshotNotFound(UUID)
    case snapshotUnreadable(UUID)
}
