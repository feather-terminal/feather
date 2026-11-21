import Foundation

public final class TerminalTab {
    public let id: UUID
    public let session: TerminalSession
    public let startedAt: Date
    public var title: String
    public var needsAttention = false
    public var commandStartedAt: Date?
    public var reportedQuietOutputAt: Date?
    public var lastReportedAt: Date?
    public var lastSeenAt: Date
    public var isAwaitingFirstVisit = false
    public var restoredActivityAt: Date?
    public var lastContentSnapshotAt: Date?
    public var lastContentSnapshotId: UUID?
    public var resumableAgentSession: AgentSession?

    public init(
        id: UUID,
        title: String,
        session: TerminalSession,
        startedAt: Date,
        lastSeenAt: Date,
        restoredActivityAt: Date?
    ) {
        self.id = id
        self.title = title
        self.session = session
        self.startedAt = startedAt
        self.lastSeenAt = lastSeenAt
        self.restoredActivityAt = restoredActivityAt
    }
}

extension TerminalTab {
    public var workingDirectory: String? {
        session.workingDirectory
    }

    public var lastActivityAt: Date {
        guard let sessionActivityAt else { return activityOriginAt }
        return max(activityOriginAt, sessionActivityAt)
    }

    public var hasChangedSinceLastContentSnapshot: Bool {
        guard let lastContentSnapshotAt, lastContentSnapshotId != nil else { return true }
        return lastActivityAt > lastContentSnapshotAt
    }

    public func markSeen(at date: Date) {
        lastSeenAt = date
        isAwaitingFirstVisit = false
    }

    public func terminate() {
        session.terminate()
    }

    private var activityOriginAt: Date {
        restoredActivityAt ?? startedAt
    }

    private var sessionActivityAt: Date? {
        let startupSettledAt = startedAt.addingTimeInterval(Tuning.startupQuietPeriod)
        return [session.lastOutputAt, session.lastInputAt]
            .compactMap { $0 }
            .filter { $0 > startupSettledAt }
            .max()
    }
}
