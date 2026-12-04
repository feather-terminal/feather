import Foundation

public struct WindowSnapshotRowState: Equatable {
    public let id: UUID
    public let createdAt: Date
    public let tabCount: Int
    public let isSelected: Bool
}

public struct TabSnapshotRowState: Equatable {
    public let id: UUID
    public let name: String
    public let agentDisplayName: String
    public let createdAt: Date
    public let lastActiveAt: Date?
    public let isSelected: Bool
}
