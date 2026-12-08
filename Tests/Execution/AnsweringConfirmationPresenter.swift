import Foundation
@testable import Confirmations

final class AnsweringConfirmationPresenter: ConfirmationPresenting, FailurePresenting {
    struct Prompt: Equatable {
        let message: String
        let detail: String
    }

    private struct PendingConfirmation {
        let onConfirm: () -> Void
        let onCancel: () -> Void
    }

    private(set) var prompts: [Prompt] = []
    private(set) var failures: [Prompt] = []
    private var pendingConfirmations: [PendingConfirmation] = []

    func confirm(
        message: String,
        detail: String,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        prompts.append(Prompt(message: message, detail: detail))
        pendingConfirmations.append(PendingConfirmation(onConfirm: onConfirm, onCancel: onCancel))
    }

    func reportFailure(message: String, detail: String) {
        failures.append(Prompt(message: message, detail: detail))
    }

    var pendingConfirmationCount: Int {
        pendingConfirmations.count
    }

    func answerOldestPendingConfirmation(accept: Bool) throws {
        guard !pendingConfirmations.isEmpty else {
            throw ExecutionError("no confirmation is currently open to answer")
        }
        let pending = pendingConfirmations.removeFirst()
        if accept {
            pending.onConfirm()
        } else {
            pending.onCancel()
        }
    }
}
