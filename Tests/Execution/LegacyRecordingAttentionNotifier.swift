import Foundation
@testable import Runtime
@testable import Tuning
@testable import Confirmations
@testable import SidebarModel
@testable import UIFontPreference
@testable import Shortcuts
@testable import AgentModel
@testable import AgentSessions
@testable import TabModel
@testable import TabController
@testable import Snapshots
@testable import Attention
@testable import Workspace

public final class LegacyRecordingAttentionNotifier: AttentionNotifier {
    public struct PostedNotification: Equatable {
        public let title: String
        public let body: String
        public let tabId: UUID
    }

    public init() {}

    public private(set) var postedNotifications: [PostedNotification] = []

    public func postAttention(title: String, body: String, tabId: UUID) {
        postedNotifications.append(PostedNotification(title: title, body: body, tabId: tabId))
    }
}
