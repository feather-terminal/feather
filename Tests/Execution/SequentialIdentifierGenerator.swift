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

public final class SequentialIdentifierGenerator: IdentifierGenerator {
    public init() {}

    private var issuedCount = 0

    public func nextIdentifier() -> UUID {
        issuedCount += 1
        return UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", issuedCount))!
    }
}
