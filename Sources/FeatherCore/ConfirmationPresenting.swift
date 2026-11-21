import Foundation

public protocol ConfirmationPresenting {
    func confirm(
        message: String,
        detail: String,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    )
}

public protocol FailurePresenting {
    func reportFailure(message: String, detail: String)
}
