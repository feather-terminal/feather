import Foundation
import TabModel

extension TerminalTab {
    public func markSeen(at date: Date) {
        lastSeenAt = date
        isAwaitingFirstVisit = false
    }

    public func terminate() {
        session.terminate()
    }
}
