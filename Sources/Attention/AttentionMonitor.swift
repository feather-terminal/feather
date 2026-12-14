import Foundation
import Runtime
import Tuning
import TabModel
import TabController

@MainActor
public final class AttentionMonitor {
    private let tabController: TabController
    private let clock: Clock
    private var scheduledPoll: ScheduledTask?

    public var isWatching: ((TerminalTab) -> Bool)?
    public var onCommandFinished: ((TerminalTab) -> Void)?
    public var onWentIdle: ((TerminalTab) -> Void)?
    public var onForegroundCommandsStarted: (([TerminalTab]) -> Void)?

    public init(tabController: TabController, clock: Clock) {
        self.tabController = tabController
        self.clock = clock
    }

    public func start() {
        scheduledPoll = clock.scheduleRepeating(every: Tuning.commandPollInterval) { [weak self] in
            self?.poll()
        }
    }

    public func stop() {
        scheduledPoll?.cancel()
        scheduledPoll = nil
    }

    private func poll() {
        let tabsThatStartedAForegroundCommandDuringThisTick = pollEveryTabCollectingNewForegroundCommands()
        guard !tabsThatStartedAForegroundCommandDuringThisTick.isEmpty else { return }
        onForegroundCommandsStarted?(tabsThatStartedAForegroundCommandDuringThisTick)
    }

    private func pollEveryTabCollectingNewForegroundCommands() -> [TerminalTab] {
        var tabsWithNewForegroundCommand: [TerminalTab] = []
        for tab in tabController.tabs {
            pollTab(tab, tabsWithNewForegroundCommand: &tabsWithNewForegroundCommand)
        }
        return tabsWithNewForegroundCommand
    }

    private func pollTab(_ tab: TerminalTab, tabsWithNewForegroundCommand: inout [TerminalTab]) {
        if isWatching?(tab) == true {
            tab.markSeen(at: clock.now())
        }

        guard tab.session.isShellRunning else { return }

        if tab.session.isForegroundCommandRunning {
            if tab.commandStartedAt == nil {
                tab.commandStartedAt = clock.now()
                tabsWithNewForegroundCommand.append(tab)
            }
            pollRunningTab(tab)
            return
        }

        guard let startedAt = tab.commandStartedAt else { return }
        tab.commandStartedAt = nil
        guard clock.now().timeIntervalSince(startedAt) >= Tuning.commandNotifyThreshold else { return }
        onCommandFinished?(tab)
    }

    private func pollRunningTab(_ tab: TerminalTab) {
        guard let lastOutputAt = tab.session.lastOutputAt, let startedAt = tab.commandStartedAt else { return }
        guard lastOutputAt > tab.lastSeenAt, lastOutputAt != tab.reportedQuietOutputAt else { return }
        guard clock.now().timeIntervalSince(lastOutputAt) >= Tuning.idleQuietPeriod else { return }
        guard clock.now().timeIntervalSince(startedAt) >= Tuning.commandNotifyThreshold else { return }
        tab.reportedQuietOutputAt = lastOutputAt
        onWentIdle?(tab)
    }
}
