import Foundation
@testable import Runtime
@testable import Attention

final class RecordingAttentionNotifier: AttentionNotifier {
    struct PostedNotification {
        let title: String
        let body: String
    }

    private(set) var postedNotifications: [PostedNotification] = []

    func postAttention(title: String, body: String, tabId: UUID) {
        postedNotifications.append(PostedNotification(title: title, body: body))
    }
}

final class ImmediateBackgroundRunner: BackgroundRunning {
    func run(_ work: @escaping () -> Void) {
        work()
    }
}

