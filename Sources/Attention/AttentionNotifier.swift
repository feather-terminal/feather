import Foundation

public protocol AttentionNotifier {
    func postAttention(title: String, body: String, tabId: UUID)
}
