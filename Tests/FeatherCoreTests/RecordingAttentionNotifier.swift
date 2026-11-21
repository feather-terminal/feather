import Foundation
@testable import FeatherCore

final class RecordingAttentionNotifier: AttentionNotifier {
    struct PostedNotification: Equatable {
        let title: String
        let body: String
        let tabId: UUID
    }

    private(set) var postedNotifications: [PostedNotification] = []

    func postAttention(title: String, body: String, tabId: UUID) {
        postedNotifications.append(PostedNotification(title: title, body: body, tabId: tabId))
    }
}
