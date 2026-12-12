import AppKit

@MainActor
public final class ShortcutActionDispatcher {
    private struct ShortcutDispatch: Equatable {
        let action: ShortcutAction
        let causingEventTimestamp: TimeInterval
    }

    private let isASheetAlreadyOnScreen: () -> Bool
    private let afterTheMenuBarHasHadItsChance: (@escaping @MainActor @Sendable () -> Void) -> Void
    private let performAction: (ShortcutAction) -> Void
    private let howManyRecentDispatchesToRemember = 8
    private var recentDispatches: [ShortcutDispatch] = []

    public init(
        isASheetAlreadyOnScreen: @escaping () -> Bool,
        afterTheMenuBarHasHadItsChance: @escaping (@escaping @MainActor @Sendable () -> Void) -> Void,
        performAction: @escaping (ShortcutAction) -> Void
    ) {
        self.isASheetAlreadyOnScreen = isASheetAlreadyOnScreen
        self.afterTheMenuBarHasHadItsChance = afterTheMenuBarHasHadItsChance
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
        remember(dispatch)
        performAction(action)
    }

    public func dispatchUnlessTheMenuBarDispatchesFirst(_ action: ShortcutAction, causedBy event: NSEvent) {
        afterTheMenuBarHasHadItsChance { [weak self] in
            self?.dispatch(action, causedBy: event)
        }
    }

    private func isTheSameEventDispatchedAgain(_ dispatch: ShortcutDispatch) -> Bool {
        recentDispatches.contains(dispatch)
    }

    private func remember(_ dispatch: ShortcutDispatch) {
        recentDispatches.append(dispatch)
        if recentDispatches.count > howManyRecentDispatchesToRemember {
            recentDispatches.removeFirst()
        }
    }
}
