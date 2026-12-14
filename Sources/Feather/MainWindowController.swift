import AppKit
import Settings
import Runtime
import Tuning
import TabModel
import TabController
import AgentSessions
import Snapshots
import Attention
import Workspace
import Shortcuts

final class MainWindowController: NSWindowController, NSWindowDelegate {
    private let confirmSheet = ConfirmSheet()
    private let terminalArea = TerminalAreaViewController()
    private var sidebar: SidebarViewController!
    private var workspace: Workspace!
    private lazy var shortcutActionDispatcher = ShortcutActionDispatcher(
        isASheetAlreadyOnScreen: { [weak self] in self?.window?.attachedSheet != nil },
        afterTheMenuBarHasHadItsChance: { work in
            DispatchQueue.main.asyncAfter(deadline: .now() + Tuning.menuBarKeyEquivalentGracePeriod) {
                MainActor.assumeIsolated(work)
            }
        },
        performAction: { [weak self] action in self?.performUserConfigurableShortcutAction(action) }
    )

    init() {
        super.init(window: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func start() {
        let clock = SystemClock()
        let tabController = TabController(
            terminalSessionFactory: LiveTerminalSessionFactory(),
            identifierGenerator: RandomIdentifierGenerator(),
            clock: clock,
            fallbackDirectory: FileManager.default.homeDirectoryForCurrentUser.path
        )
        let store = SnapshotStore(rootDirectory: SnapshotLocation.root, timeZone: .current)
        let processTreeReader = LiveProcessTreeReader()
        let claudeSessionReader = ClaudeSessionReader(
            claudeRootDirectory: FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent(".claude"),
            processTreeReader: processTreeReader
        )
        let codexRootDirectory = ProcessInfo.processInfo.environment["CODEX_HOME"].map {
            URL(fileURLWithPath: $0)
        } ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex")
        let agentSessionReader = AgentSessionReader(
            claudeSessionReader: claudeSessionReader,
            codexSessionReader: CodexSessionReader(
                codexRootDirectory: codexRootDirectory, processTreeReader: processTreeReader
            )
        )
        let restorer = TabRestorer(
            tabController: tabController,
            store: store,
            agentSessionReader: agentSessionReader
        )
        workspace = Workspace(
            tabController: tabController,
            attentionMonitor: AttentionMonitor(tabController: tabController, clock: clock),
            notifier: Notifier(),
            confirmationPresenter: confirmSheet,
            failurePresenter: confirmSheet,
            store: store,
            snapshotRecorder: SnapshotRecorder(
                store: store,
                clock: clock,
                identifierGenerator: RandomIdentifierGenerator(),
                agentSessionReader: agentSessionReader
            ),
            snapshotCollector: SnapshotCollector(store: store),
            backgroundRunner: DispatchBackgroundRunner(),
            snapshotBrowserPresenter: SnapshotBrowserPresenter(
                store: store,
                restorer: restorer,
                failurePresenter: confirmSheet
            ),
            sessionBrowserPresenter: SessionBrowserPresenter(
                store: store,
                restorer: restorer,
                failurePresenter: confirmSheet
            ),
            clock: clock
        )
        workspace.isApplicationFocused = { NSApp.isActive }

        sidebar = SidebarViewController()
        sidebar.onRowClicked = { [weak self] index in self?.workspace.activateTab(at: index) }
        sidebar.onCloseRequested = { [weak self] tabId in self?.requestClose(ofTabWithId: tabId) }
        sidebar.onRenamed = { [weak self] tabId, title in self?.rename(tabWithId: tabId, to: title) }
        sidebar.onRenameFinished = { [weak self] in self?.terminalArea.focusTerminal() }
        sidebar.onRowMoved = { [weak self] fromIndex, toIndex in
            self?.workspace.moveTab(fromIndex: fromIndex, toIndex: toIndex)
        }

        workspace.onSidebarChanged = { [weak self] rows in self?.sidebar.render(rows) }
        workspace.onActiveTabChanged = { [weak self] tab in
            self?.terminalArea.show(tab)
            self?.terminalArea.focusTerminal()
        }
        workspace.onWindowTitleChanged = { [weak self] title in self?.window?.title = title }

        let splitViewController = NSSplitViewController()
        let sidebarItem = NSSplitViewItem(viewController: sidebar)
        sidebarItem.minimumThickness = Theme.sidebarMinWidth
        sidebarItem.canCollapse = false
        splitViewController.addSplitViewItem(sidebarItem)

        let terminalItem = NSSplitViewItem(viewController: terminalArea)
        terminalItem.minimumThickness = Theme.terminalMinWidth
        splitViewController.addSplitViewItem(terminalItem)
        splitViewController.splitView.dividerStyle = .thin
        splitViewController.splitView.autosaveName = "FeatherSidebar"

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Theme.windowSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Feather"
        window.minSize = Theme.windowMinSize
        window.contentViewController = splitViewController
        window.delegate = self
        Self.sizeToVisibleScreen(window)
        self.window = window
        confirmSheet.window = window

        splitViewController.splitView.setPosition(Theme.sidebarWidth, ofDividerAt: 0)
        workspace.start()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationBecameActive),
            name: NSApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    func requestQuit(onDecision: @escaping (Bool) -> Void) {
        workspace.requestQuit(onDecision: onDecision)
    }

    func terminateAllSessionsImmediately() {
        workspace.terminateAllTabsImmediately()
    }

    @objc private func applicationBecameActive() {
        workspace.applicationBecameActive()
    }

    func focusTab(withId id: UUID) {
        window?.makeKeyAndOrderFront(nil)
        workspace.focusTab(withId: id)
        terminalArea.focusTerminal()
    }

    private static func sizeToVisibleScreen(_ window: NSWindow) {
        guard let screen = window.screen ?? NSScreen.main else {
            window.setContentSize(Theme.windowSize)
            window.center()
            return
        }
        window.setFrame(screen.visibleFrame, display: true)
    }

    private func requestClose(ofTabWithId id: UUID) {
        guard let tab = workspace.tabs.first(where: { $0.id == id }) else { return }
        workspace.requestClose(of: tab)
    }

    private func rename(tabWithId id: UUID, to title: String) {
        guard let tab = workspace.tabs.first(where: { $0.id == id }) else { return }
        workspace.renameTab(tab, to: title)
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        NSApp.terminate(nil)
        return false
    }

    private func openNewTab() {
        workspace.openTab()
    }

    private func closeActiveTab() {
        workspace.requestCloseOfActiveTab()
    }

    private func beginRenamingActiveTab() {
        sidebar.beginRenamingSelectedRow()
    }

    private func openSnapshotBrowser() {
        let browser = SnapshotBrowserViewController(
            windowPresenter: workspace.snapshotBrowserPresenter,
            sessionPresenter: workspace.sessionBrowserPresenter
        )
        window?.contentViewController?.presentAsSheet(browser)
    }

    private func openSettings() {
        let settings = SettingsViewController()
        settings.onAppearanceChanged = { [weak self] in
            guard let self else { return }
            sidebar.render(workspace.sidebarRows)
        }
        window?.contentViewController?.presentAsSheet(settings)
    }

    @objc func findInTerminal(_: Any?) {
        terminalArea.beginSearch()
    }

    private func snapshotWindow() {
        workspace.requestWindowSnapshot()
    }

    @objc func performUserConfigurableShortcut(_ sender: Any?) {
        guard let menuItem = sender as? NSMenuItem,
              let action = ShortcutMenu.action(forMenuItem: menuItem)
        else { return }
        shortcutActionDispatcher.dispatch(action, causedBy: NSApp.currentEvent)
    }

    func dispatchShortcutFromTheKeyMonitor(_ action: ShortcutAction, causedBy event: NSEvent) {
        shortcutActionDispatcher.dispatchUnlessTheMenuBarDispatchesFirst(action, causedBy: event)
    }

    private func performUserConfigurableShortcutAction(_ action: ShortcutAction) {
        switch action {
        case .newTab: openNewTab()
        case .closeTab: closeActiveTab()
        case .renameTab: beginRenamingActiveTab()
        case .openSnapshot: openSnapshotBrowser()
        case .saveSnapshot: snapshotWindow()
        case .openSettings: openSettings()
        }
    }
}
