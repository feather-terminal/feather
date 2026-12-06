import AppKit

public final class ShortcutActionDispatcher {
    private struct ShortcutDispatch: Equatable {
        let action: ShortcutAction
        let causingEventTimestamp: TimeInterval
    }

    private let isASheetAlreadyOnScreen: () -> Bool
    private let performAction: (ShortcutAction) -> Void
    private var mostRecentDispatch: ShortcutDispatch?

    public init(isASheetAlreadyOnScreen: @escaping () -> Bool, performAction: @escaping (ShortcutAction) -> Void) {
        self.isASheetAlreadyOnScreen = isASheetAlreadyOnScreen
        self.performAction = performAction
    }

    public func dispatch(_ action: ShortcutAction, causedBy event: NSEvent?) {
        guard !isASheetAlreadyOnScreen() else { return }
        guard let event else {
            performAction(action)
            return
        }
        let dispatch = ShortcutDispatch(action: action, causingEventTimestamp: event.timestamp)
        guard !isTheSameEventDispatchedAgain(dispatch) else { return }
        mostRecentDispatch = dispatch
        performAction(action)
    }

    private func isTheSameEventDispatchedAgain(_ dispatch: ShortcutDispatch) -> Bool {
        dispatch == mostRecentDispatch
    }
}
