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

public final class LegacyAnsweringConfirmationPresenter: ConfirmationPresenting, FailurePresenting {
    public struct Prompt: Equatable {
        public let message: String
        public let detail: String

        public init(message: String, detail: String) {
            self.message = message
            self.detail = detail
        }
    }

    public init() {}

    public var answer = true
    public private(set) var prompts: [Prompt] = []
    public private(set) var failures: [Prompt] = []

    public func confirm(
        message: String,
        detail: String,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        prompts.append(Prompt(message: message, detail: detail))
        if answer {
            onConfirm()
        } else {
            onCancel()
        }
    }

    public func reportFailure(message: String, detail: String) {
        failures.append(Prompt(message: message, detail: detail))
    }
}
