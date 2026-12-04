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

public final class LegacyImmediateBackgroundRunner: BackgroundRunning {
    public init() {}

    public func run(_ work: @escaping () -> Void) {
        work()
    }
}
