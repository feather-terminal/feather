import Foundation
import Runtime
import Tuning
import TabModel
import TabController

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
        // Collected across the whole tick, rather than reported tab by tab, so a caller that
        // reacts to a newly started command (e.g. snapshotting the window) sees every tab that
        // started one in this same tick as a single batch — not as one call per tab, which for a
        // window with several tabs starting agents at once would mean one redundant snapshot per
        // tab instead of one for the whole tick.
        var tabsWithNewForegroundCommand: [TerminalTab] = []
        for tab in tabController.tabs {
            pollTab(tab, tabsWithNewForegroundCommand: &tabsWithNewForegroundCommand)
        }
        if !tabsWithNewForegroundCommand.isEmpty {
            onForegroundCommandsStarted?(tabsWithNewForegroundCommand)
        }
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
