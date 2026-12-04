import Foundation

public struct AgentSessionRowState: Equatable {
    public let tabSnapshotId: UUID
    public let name: String
    public let agentDisplayName: String
    public let workingDirectory: String
    public let lastActiveAt: Date?
    public let isSelected: Bool
}
