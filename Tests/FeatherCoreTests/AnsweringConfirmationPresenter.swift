import Foundation
@testable import FeatherCore

final class AnsweringConfirmationPresenter: ConfirmationPresenting, FailurePresenting {
    struct Prompt: Equatable {
        let message: String
        let detail: String
    }

    var answer = true
    private(set) var prompts: [Prompt] = []
    private(set) var failures: [Prompt] = []

    func confirm(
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

    func reportFailure(message: String, detail: String) {
        failures.append(Prompt(message: message, detail: detail))
    }
}

final class SequentialIdentifierGenerator: IdentifierGenerator {
    private var issuedCount = 0

    func nextIdentifier() -> UUID {
        issuedCount += 1
        return Self.identifier(number: issuedCount)
    }

    static func identifier(number: Int) -> UUID {
        UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", number))!
    }
}
