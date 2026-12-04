import Foundation
import Runtime
import Tuning
import Confirmations
import SidebarModel
import TabModel
import TabController
import Attention
import Snapshots

public final class Workspace {
    private let tabController: TabController
    private let attentionMonitor: AttentionMonitor
    private let notifier: AttentionNotifier
    private let confirmationPresenter: ConfirmationPresenting
    private let failurePresenter: FailurePresenting
    private let store: SnapshotStoring
    private let snapshotRecorder: SnapshotRecorder
    private let snapshotCollector: SnapshotCollector
    private let backgroundRunner: BackgroundRunning
    private let clock: Clock

    public let snapshotBrowserPresenter: SnapshotBrowserPresenter
    public let sessionBrowserPresenter: SessionBrowserPresenter

    public var isApplicationFocused: () -> Bool = { true }

    public var onSidebarChanged: (([SidebarRowState]) -> Void)?
    public var onActiveTabChanged: ((TerminalTab?) -> Void)?
    public var onWindowTitleChanged: ((String) -> Void)?

    public init(
        tabController: TabController,
        attentionMonitor: AttentionMonitor,
        notifier: AttentionNotifier,
        confirmationPresenter: ConfirmationPresenting,
        failurePresenter: FailurePresenting,
        store: SnapshotStoring,
        snapshotRecorder: SnapshotRecorder,
        snapshotCollector: SnapshotCollector,
        backgroundRunner: BackgroundRunning,
        snapshotBrowserPresenter: SnapshotBrowserPresenter,
        sessionBrowserPresenter: SessionBrowserPresenter,
        clock: Clock
    ) {
        self.tabController = tabController
        self.attentionMonitor = attentionMonitor
        self.notifier = notifier
        self.confirmationPresenter = confirmationPresenter
        self.failurePresenter = failurePresenter
        self.store = store
        self.snapshotRecorder = snapshotRecorder
        self.snapshotCollector = snapshotCollector
        self.backgroundRunner = backgroundRunner
        self.snapshotBrowserPresenter = snapshotBrowserPresenter
        self.sessionBrowserPresenter = sessionBrowserPresenter
        self.clock = clock
    }

    public var tabs: [TerminalTab] {
        tabController.tabs
    }

    public var activeTab: TerminalTab? {
        tabController.activeTab
    }

    public var tabCount: Int {
        tabController.tabs.count
    }

    public var windowTitle: String {
        tabController.activeTab.map { "Feather — \($0.title)" } ?? "Feather"
    }

    public var sidebarRows: [SidebarRowState] {
        tabController.tabs.enumerated().map { index, tab in
            SidebarRowState(
                tabId: tab.id,
                title: tab.title,
                needsAttention: tab.needsAttention,
                isSelected: index == tabController.activeIndex
            )
        }
    }

    public func start() {
        store.deleteLegacyContentSnapshots()

        attentionMonitor.isWatching = { [weak self] tab in
            guard let self else { return false }
            return isApplicationFocused() && tab === tabController.activeTab
        }
        attentionMonitor.onCommandFinished = { [weak self] tab in
            self?.reportAttention(for: tab, body: "A command finished.")
        }
        attentionMonitor.onWentIdle = { [weak self] tab in
            self?.reportAttention(for: tab, body: "Waiting for input.")
        }
        attentionMonitor.onForegroundCommandsStarted = { [weak self] tabs in
            guard let self else { return }
            guard tabs.contains(where: { self.snapshotRecorder.hasResumableAgentSession(in: $0) }) else { return }
            self.recordWindowSnapshot()
        }

        tabController.onTabSpawned = { [weak self] tab in
            tab.session.onBell = { [weak self] in
                self?.reportAttention(for: tab, body: "The terminal is asking for attention.")
            }
            tab.session.onNotify = { [weak self] message in
                self?.reportAttention(for: tab, body: message)
            }
            tab.session.onExitCommandTyped = { [weak self] in
                _ = self?.recordSnapshotBeforeClosing(tab)
            }
        }
        tabController.onTabsChanged = { [weak self] in self?.publishSidebar() }
        tabController.onActiveTabChanged = { [weak self] in self?.publishActiveTab() }
        tabController.snapshotBeforeClosing = { [weak self] tab in
            self?.recordSnapshotBeforeClosing(tab) ?? false
        }

        backgroundRunner.run { [snapshotCollector] in snapshotCollector.collect() }
        attentionMonitor.start()
    }

    public func openTab() {
        tabController.addTab()
    }

    public func activateTab(at index: Int) {
        tabController.activateTab(at: index)
    }

    public func moveTab(fromIndex: Int, toIndex: Int) {
        tabController.moveTab(fromIndex: fromIndex, toIndex: toIndex)
    }

    public func focusTab(withId id: UUID) {
        tabController.activateTab(withId: id)
        tabController.markActiveTabSeen()
    }

    public func renameTab(_ tab: TerminalTab, to title: String) {
        guard tabController.renameTab(tab, to: title) else { return }
        recordWindowSnapshot()
    }

    public func applicationBecameActive() {
        tabController.markActiveTabSeen()
    }

    public func requestCloseOfActiveTab() {
        guard let tab = tabController.activeTab else { return }
        requestClose(of: tab)
    }

    public func requestClose(of tab: TerminalTab) {
        confirmationPresenter.confirm(
            message: "Close tab “\(tab.title)”?",
            detail: "The shell running in this tab will be terminated."
        ) { [weak self] in
            self?.tabController.closeTab(tab)
        } onCancel: {}
    }

    public func requestQuit(onDecision: @escaping (Bool) -> Void) {
        let count = tabController.tabs.count
        guard count > 0 else {
            onDecision(true)
            return
        }
        confirmationPresenter.confirm(
            message: "Close Feather?",
            detail: count == 1 ? "1 tab will be closed." : "\(count) tabs will be closed."
        ) { [weak self] in
            let recorded = self?.recordWindowSnapshot() ?? false
            self?.tabController.terminateAllTabs()
            onDecision(recorded)
        } onCancel: {
            onDecision(false)
        }
    }

    public func requestWindowSnapshot() {
        let count = tabController.tabs.count
        guard count > 0 else { return }
        confirmationPresenter.confirm(
            message: "Snapshot this window?",
            detail: count == 1 ? "1 tab will be saved." : "\(count) tabs will be saved."
        ) { [weak self] in
            self?.recordWindowSnapshot()
        } onCancel: {}
    }

    /// Kills every tab's shell (and whatever it's running) immediately, bypassing the usual
    /// close/quit confirmation and snapshotting — for a termination request that gives us no
    /// time to ask anything, such as a SIGTERM delivered outside the normal AppKit quit flow.
    public func terminateAllTabsImmediately() {
        tabController.terminateAllTabs()
    }

    public func stop() {
        attentionMonitor.stop()
    }

    @discardableResult
    public func recordWindowSnapshot() -> Bool {
        guard !tabController.tabs.isEmpty else { return true }
        do {
            try snapshotRecorder.recordWindow(of: tabController.tabs)
            return true
        } catch {
            failurePresenter.reportFailure(
                message: "Could not save a snapshot of this window.",
                detail: "\(error)"
            )
            return false
        }
    }

    private func recordSnapshotBeforeClosing(_ tab: TerminalTab) -> Bool {
        do {
            try snapshotRecorder.recordWindow(of: tabController.tabs)
            return true
        } catch {
            failurePresenter.reportFailure(
                message: "Could not save a snapshot of tab “\(tab.title)”.",
                detail: "The tab was left open so its work is not lost. \(error)"
            )
            return false
        }
    }

    private func reportAttention(for tab: TerminalTab, body: String) {
        guard !tab.isAwaitingFirstVisit else { return }
        guard !(isApplicationFocused() && tab === tabController.activeTab) else { return }
        if let lastReportedAt = tab.lastReportedAt,
           clock.now().timeIntervalSince(lastReportedAt) < Tuning.attentionDebounce {
            return
        }
        tab.lastReportedAt = clock.now()
        tabController.flagAttention(tab)
        notifier.postAttention(title: tab.title, body: body, tabId: tab.id)
    }

    private func publishSidebar() {
        onSidebarChanged?(sidebarRows)
    }

    private func publishActiveTab() {
        tabController.markActiveTabSeen()
        onSidebarChanged?(sidebarRows)
        onActiveTabChanged?(tabController.activeTab)
        onWindowTitleChanged?(windowTitle)
    }
}
