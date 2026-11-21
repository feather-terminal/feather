import Foundation

public struct SidebarRowState: Equatable {
    public let tabId: UUID
    public let title: String
    public let needsAttention: Bool
    public let isSelected: Bool

    public init(tabId: UUID, title: String, needsAttention: Bool, isSelected: Bool) {
        self.tabId = tabId
        self.title = title
        self.needsAttention = needsAttention
        self.isSelected = isSelected
    }
}
