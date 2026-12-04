import AppKit
import Settings
import Snapshots

final class SnapshotBrowserViewController: NSViewController {
    private struct Column {
        let identifier: String
        let title: String
        let width: CGFloat
    }

    private enum ColumnIdentifier {
        static let when = "when"
        static let tabs = "tabs"
        static let name = "name"
        static let agent = "agent"
        static let snapshot = "snapshot"
        static let lastActive = "lastActive"
        static let directory = "directory"
    }

    private let windowPresenter: SnapshotBrowserPresenter
    private let sessionPresenter: SessionBrowserPresenter

    private let modeControl = NSSegmentedControl(
        labels: ["Restore Window", "Restore Session"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let contentContainer = NSView()

    private let windowPaneView = NSView()
    private let windowTableView = NSTableView()
    private let tabTableView = NSTableView()
    private var windowScrollView: NSScrollView!
    private let windowLoadingIndicator = NSProgressIndicator()
    private var isLoadingMoreWindowSnapshots = false
    private lazy var restoreWindowButton = NSButton(
        title: "Restore Window", target: self, action: #selector(restoreWindow)
    )

    private let sessionPaneView = NSView()
    private let sessionTableView = NSTableView()
    private var sessionScrollView: NSScrollView!
    private let sessionLoadingIndicator = NSProgressIndicator()
    private var isLoadingMoreSessions = false
    private lazy var restoreSessionButton = NSButton(
        title: "Restore", target: self, action: #selector(restoreSelectedSession)
    )

    private let dateFormatter = SnapshotBrowserViewController.makeDateFormatter()
    private var isRenderingRows = false
    private var hasLoadedWindowSnapshots = false
    private var hasLoadedSessions = false

    init(windowPresenter: SnapshotBrowserPresenter, sessionPresenter: SessionBrowserPresenter) {
        self.windowPresenter = windowPresenter
        self.sessionPresenter = sessionPresenter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private static func makeDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter
    }

    override func loadView() {
        view = NSView(frame: NSRect(origin: .zero, size: Theme.snapshotBrowserSize))
        preferredContentSize = Theme.snapshotBrowserSize

        modeControl.translatesAutoresizingMaskIntoConstraints = false
        modeControl.target = self
        modeControl.action = #selector(modeChanged)
        modeControl.selectedSegment = 0

        buildWindowPane()
        buildSessionPane()

        contentContainer.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(modeControl)
        view.addSubview(contentContainer)

        NSLayoutConstraint.activate([
            modeControl.topAnchor.constraint(equalTo: view.topAnchor, constant: Theme.snapshotBrowserSpacing),
            modeControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.snapshotBrowserSpacing),
            modeControl.heightAnchor.constraint(equalToConstant: Theme.snapshotBrowserModeRowHeight),

            contentContainer.topAnchor.constraint(equalTo: modeControl.bottomAnchor, constant: Theme.snapshotBrowserSpacing),
            contentContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        showPane(windowPaneView)
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        // Pinning min/max to the same size blocks dragging to resize without touching styleMask —
        // mutating styleMask on an already-presented sheet broke its interactivity entirely.
        view.window?.minSize = Theme.snapshotBrowserSize
        view.window?.maxSize = Theme.snapshotBrowserSize
        loadWindowSnapshotsIfNeeded()
    }

    // NSTabView did not reliably resize a programmatically-selected tab's view to the already-
    // established content area (it would keep whatever minimal size it had when first inserted),
    // so panes are swapped by hand: remove whichever is showing, add the other, and pin it fresh
    // to the container's edges every time — plain Auto Layout, no caching to go stale.
    private func showPane(_ pane: NSView) {
        contentContainer.subviews.forEach { $0.removeFromSuperview() }
        contentContainer.addSubview(pane)
        NSLayoutConstraint.activate([
            pane.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            pane.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            pane.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            pane.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor)
        ])
    }

    @objc private func modeChanged() {
        if modeControl.selectedSegment == 1 {
            showPane(sessionPaneView)
            loadSessionsIfNeeded()
        } else {
            showPane(windowPaneView)
            loadWindowSnapshotsIfNeeded()
        }
    }

    private func loadWindowSnapshotsIfNeeded() {
        guard !hasLoadedWindowSnapshots else { return }
        hasLoadedWindowSnapshots = true
        windowPresenter.onRowsChanged = { [weak self] in self?.renderWindowRows() }
        windowPresenter.loadWindowSnapshots()
        renderWindowRows()
    }

    private func loadSessionsIfNeeded() {
        guard !hasLoadedSessions else { return }
        hasLoadedSessions = true
        sessionPresenter.onRowsChanged = { [weak self] in self?.renderSessionRows() }
        sessionPresenter.loadSessions()
        renderSessionRows()
    }

    private func renderWindowRows() {
        isRenderingRows = true
        defer { isRenderingRows = false }
        isLoadingMoreWindowSnapshots = false
        windowLoadingIndicator.stopAnimation(nil)
        windowLoadingIndicator.isHidden = true
        windowTableView.reloadData()
        tabTableView.reloadData()
        select(rowAt: windowPresenter.windowRows.firstIndex(where: \.isSelected), in: windowTableView)
        select(rowAt: windowPresenter.tabRows.firstIndex(where: \.isSelected), in: tabTableView)
        restoreWindowButton.isEnabled = windowPresenter.windowRows.contains(where: \.isSelected)
    }

    private func renderSessionRows() {
        isRenderingRows = true
        defer { isRenderingRows = false }
        isLoadingMoreSessions = false
        sessionLoadingIndicator.stopAnimation(nil)
        sessionLoadingIndicator.isHidden = true
        sessionTableView.reloadData()
        select(rowAt: sessionPresenter.sessionRows.firstIndex(where: \.isSelected), in: sessionTableView)
        restoreSessionButton.isEnabled = sessionPresenter.sessionRows.contains(where: \.isSelected)
    }

    private func select(rowAt index: Int?, in tableView: NSTableView) {
        guard let index else {
            tableView.deselectAll(nil)
            return
        }
        tableView.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)
    }

    private func buildWindowPane() {
        windowPaneView.translatesAutoresizingMaskIntoConstraints = false
        let tables = makeSplitView()
        let buttons = makeWindowButtonRow()
        windowPaneView.addSubview(tables)
        windowPaneView.addSubview(buttons)

        NSLayoutConstraint.activate([
            tables.topAnchor.constraint(equalTo: windowPaneView.topAnchor),
            tables.leadingAnchor.constraint(
                equalTo: windowPaneView.leadingAnchor, constant: Theme.snapshotBrowserSpacing
            ),
            tables.trailingAnchor.constraint(
                equalTo: windowPaneView.trailingAnchor, constant: -Theme.snapshotBrowserSpacing
            ),
            tables.bottomAnchor.constraint(equalTo: buttons.topAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.leadingAnchor.constraint(
                equalTo: windowPaneView.leadingAnchor, constant: Theme.snapshotBrowserSpacing
            ),
            buttons.trailingAnchor.constraint(
                equalTo: windowPaneView.trailingAnchor, constant: -Theme.snapshotBrowserSpacing
            ),
            buttons.bottomAnchor.constraint(
                equalTo: windowPaneView.bottomAnchor, constant: -Theme.snapshotBrowserSpacing
            ),
            buttons.heightAnchor.constraint(
                equalToConstant: Theme.snapshotBrowserButtonRowHeight - 2 * Theme.snapshotBrowserSpacing
            )
        ])
    }

    /// Same template as `buildWindowPane()`, minus the window table on the left: one scroll view
    /// through the same `makeScrollView(around:columns:)` helper, wrapped in the same
    /// `makeTableStack(_:)` component, plus a button row pinned the same way.
    private func buildSessionPane() {
        sessionPaneView.translatesAutoresizingMaskIntoConstraints = false
        let scrollView = makeScrollView(
            around: sessionTableView,
            columns: [
                Column(identifier: ColumnIdentifier.name, title: "Tab", width: Theme.snapshotBrowserNameColumnWidth),
                Column(
                    identifier: ColumnIdentifier.agent,
                    title: "Agent",
                    width: Theme.snapshotBrowserAgentColumnWidth
                ),
                Column(
                    identifier: ColumnIdentifier.directory,
                    title: "Directory",
                    width: Theme.snapshotBrowserDirectoryColumnWidth
                ),
                Column(
                    identifier: ColumnIdentifier.lastActive,
                    title: "Last active",
                    width: Theme.snapshotBrowserDateColumnWidth
                )
            ]
        )
        sessionScrollView = scrollView
        scrollView.contentView.postsBoundsChangedNotifications = true
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sessionScrollViewDidScroll),
            name: NSView.boundsDidChangeNotification,
            object: scrollView.contentView
        )

        let table = makeTableStack([(scrollView, nil)])
        let buttons = makeSessionButtonRow()
        sessionPaneView.addSubview(table)
        sessionPaneView.addSubview(buttons)

        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: sessionPaneView.topAnchor),
            table.leadingAnchor.constraint(
                equalTo: sessionPaneView.leadingAnchor, constant: Theme.snapshotBrowserSpacing
            ),
            table.trailingAnchor.constraint(
                equalTo: sessionPaneView.trailingAnchor, constant: -Theme.snapshotBrowserSpacing
            ),
            table.bottomAnchor.constraint(equalTo: buttons.topAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.leadingAnchor.constraint(
                equalTo: sessionPaneView.leadingAnchor, constant: Theme.snapshotBrowserSpacing
            ),
            buttons.trailingAnchor.constraint(
                equalTo: sessionPaneView.trailingAnchor, constant: -Theme.snapshotBrowserSpacing
            ),
            buttons.bottomAnchor.constraint(
                equalTo: sessionPaneView.bottomAnchor, constant: -Theme.snapshotBrowserSpacing
            ),
            buttons.heightAnchor.constraint(
                equalToConstant: Theme.snapshotBrowserButtonRowHeight - 2 * Theme.snapshotBrowserSpacing
            )
        ])
    }

    private func makeSplitView() -> NSView {
        let windows = makeScrollView(
            around: windowTableView,
            columns: [
                Column(
                    identifier: ColumnIdentifier.when,
                    title: "When",
                    width: Theme.snapshotBrowserDateColumnWidth
                ),
                Column(
                    identifier: ColumnIdentifier.tabs,
                    title: "Tabs",
                    width: Theme.snapshotBrowserCountColumnWidth
                )
            ]
        )
        let tabs = makeScrollView(
            around: tabTableView,
            columns: [
                Column(
                    identifier: ColumnIdentifier.name,
                    title: "Tab",
                    width: Theme.snapshotBrowserNameColumnWidth
                ),
                Column(
                    identifier: ColumnIdentifier.agent,
                    title: "Agent",
                    width: Theme.snapshotBrowserAgentColumnWidth
                ),
                Column(
                    identifier: ColumnIdentifier.snapshot,
                    title: "Snapshot",
                    width: Theme.snapshotBrowserDateColumnWidth
                ),
                Column(
                    identifier: ColumnIdentifier.lastActive,
                    title: "Last active",
                    width: Theme.snapshotBrowserDateColumnWidth
                )
            ]
        )
        windowScrollView = windows
        windows.contentView.postsBoundsChangedNotifications = true
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(windowScrollViewDidScroll),
            name: NSView.boundsDidChangeNotification,
            object: windows.contentView
        )
        return makeTableStack([(windows, Theme.snapshotBrowserWindowPaneWidth), (tabs, nil)])
    }

    /// The single component both panes use to lay out their scroll views: a horizontal stack
    /// with `.fill` distribution, so every scroll view stretches to the stack's full height
    /// regardless of how many rows it currently holds (NSStackView's default distribution does
    /// NOT do this, and a scroll view's own intrinsic size tracks its row count — without `.fill`
    /// an empty table collapses even though a populated one happens to look fine).
    private func makeTableStack(_ scrollViews: [(view: NSScrollView, fixedWidth: CGFloat?)]) -> NSView {
        for (scrollView, fixedWidth) in scrollViews {
            guard let fixedWidth else { continue }
            scrollView.widthAnchor.constraint(equalToConstant: fixedWidth).isActive = true
        }
        let stack = NSStackView(views: scrollViews.map(\.view))
        stack.distribution = .fill
        stack.spacing = Theme.snapshotBrowserSpacing
        return stack
    }

    private func makeScrollView(around tableView: NSTableView, columns: [Column]) -> NSScrollView {
        for column in columns {
            tableView.addTableColumn(makeColumn(column))
        }
        tableView.rowHeight = Theme.sidebarRowHeight
        tableView.style = .inset
        tableView.columnAutoresizingStyle = .firstColumnOnlyAutoresizingStyle
        tableView.autoresizingMask = [.width]
        tableView.allowsEmptySelection = true
        tableView.allowsMultipleSelection = false
        tableView.usesAlternatingRowBackgroundColors = true
        tableView.dataSource = self
        tableView.delegate = self

        let scrollView = NSScrollView()
        scrollView.documentView = tableView
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .bezelBorder
        return scrollView
    }

    private func makeColumn(_ column: Column) -> NSTableColumn {
        let tableColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier(column.identifier))
        tableColumn.title = column.title
        tableColumn.width = column.width
        tableColumn.minWidth = column.width
        tableColumn.resizingMask = .autoresizingMask
        return tableColumn
    }

    private func makeWindowButtonRow() -> NSView {
        windowLoadingIndicator.style = .spinning
        windowLoadingIndicator.controlSize = .small
        windowLoadingIndicator.isHidden = true
        restoreWindowButton.isEnabled = false

        let close = NSButton(title: "Close", target: self, action: #selector(closeBrowser))
        close.keyEquivalent = "\u{1b}"

        let stack = NSStackView(views: [windowLoadingIndicator, restoreWindowButton, close])
        stack.spacing = Theme.snapshotBrowserSpacing
        stack.alignment = .centerY
        return stack
    }

    private func makeSessionButtonRow() -> NSView {
        sessionLoadingIndicator.style = .spinning
        sessionLoadingIndicator.controlSize = .small
        sessionLoadingIndicator.isHidden = true
        restoreSessionButton.isEnabled = false

        let close = NSButton(title: "Close", target: self, action: #selector(closeBrowser))
        close.keyEquivalent = "\u{1b}"

        let stack = NSStackView(views: [sessionLoadingIndicator, restoreSessionButton, close])
        stack.spacing = Theme.snapshotBrowserSpacing
        stack.alignment = .centerY
        return stack
    }

    @objc private func windowScrollViewDidScroll() {
        guard !isLoadingMoreWindowSnapshots, windowPresenter.canLoadMoreWindowSnapshots else { return }
        let scrolledNearTheBottom = windowScrollView.documentVisibleRect.maxY
            >= windowTableView.bounds.height - Theme.sidebarRowHeight
        guard scrolledNearTheBottom else { return }
        isLoadingMoreWindowSnapshots = true
        windowLoadingIndicator.isHidden = false
        windowLoadingIndicator.startAnimation(nil)
        windowPresenter.loadMoreWindowSnapshots()
    }

    @objc private func restoreWindow() {
        windowPresenter.restoreSelectedWindow()
        closeBrowser()
    }

    @objc private func restoreSelectedSession() {
        sessionPresenter.restoreSelectedSession()
        closeBrowser()
    }

    @objc private func sessionScrollViewDidScroll() {
        guard !isLoadingMoreSessions, sessionPresenter.canLoadMoreSessions else { return }
        let scrolledNearTheBottom = sessionScrollView.documentVisibleRect.maxY
            >= sessionTableView.bounds.height - Theme.sidebarRowHeight
        guard scrolledNearTheBottom else { return }
        isLoadingMoreSessions = true
        sessionLoadingIndicator.isHidden = false
        sessionLoadingIndicator.startAnimation(nil)
        sessionPresenter.loadMoreSessions()
    }

    @objc private func closeBrowser() {
        presentingViewController?.dismiss(self)
    }
}

extension SnapshotBrowserViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        if tableView === windowTableView { return windowPresenter.windowRows.count }
        if tableView === tabTableView { return windowPresenter.tabRows.count }
        return sessionPresenter.sessionRows.count
    }
}

extension SnapshotBrowserViewController: NSTableViewDelegate {
    func tableViewSelectionDidChange(_ notification: Notification) {
        guard !isRenderingRows, let tableView = notification.object as? NSTableView,
              tableView.selectedRow >= 0 else { return }
        if tableView === windowTableView {
            windowPresenter.selectWindowSnapshot(at: tableView.selectedRow)
        } else if tableView === tabTableView {
            windowPresenter.selectTabSnapshot(at: tableView.selectedRow)
        } else {
            sessionPresenter.selectSession(at: tableView.selectedRow)
        }
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let cell = tableView.makeView(withIdentifier: SnapshotRowCellView.identifier, owner: self)
            as? SnapshotRowCellView ?? makeCell()
        cell.configure(title: text(in: tableView, column: tableColumn, row: row), maxWidth: tableColumn?.width ?? 0)
        return cell
    }

    private func makeCell() -> SnapshotRowCellView {
        let cell = SnapshotRowCellView()
        cell.identifier = SnapshotRowCellView.identifier
        return cell
    }

    private func text(in tableView: NSTableView, column: NSTableColumn?, row: Int) -> String {
        guard let identifier = column?.identifier.rawValue else { return "" }
        if tableView === windowTableView {
            let state = windowPresenter.windowRows[row]
            switch identifier {
            case ColumnIdentifier.when: return dateFormatter.string(from: state.createdAt)
            case ColumnIdentifier.tabs: return "\(state.tabCount)"
            default: return ""
            }
        }
        if tableView === tabTableView {
            let state = windowPresenter.tabRows[row]
            switch identifier {
            case ColumnIdentifier.name: return state.name
            case ColumnIdentifier.agent: return state.agentDisplayName
            case ColumnIdentifier.snapshot: return dateFormatter.string(from: state.createdAt)
            case ColumnIdentifier.lastActive: return state.lastActiveAt.map(dateFormatter.string(from:)) ?? "—"
            default: return ""
            }
        }
        let state = sessionPresenter.sessionRows[row]
        switch identifier {
        case ColumnIdentifier.name: return state.name
        case ColumnIdentifier.agent: return state.agentDisplayName
        case ColumnIdentifier.directory: return state.workingDirectory
        case ColumnIdentifier.lastActive: return state.lastActiveAt.map(dateFormatter.string(from:)) ?? "—"
        default: return ""
        }
    }
}
