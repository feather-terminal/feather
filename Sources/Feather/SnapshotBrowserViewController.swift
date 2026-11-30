import AppKit
import FeatherSettings
import FeatherCore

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
    }

    private let windowPresenter: SnapshotBrowserPresenter
    private let sessionBrowser: SessionBrowserViewController
    private let modeControl = NSSegmentedControl(
        labels: ["Restore Window", "Restore Session"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let windowPaneView = NSView()
    private let windowTableView = NSTableView()
    private let tabTableView = NSTableView()
    private let dateFormatter = SnapshotBrowserViewController.makeDateFormatter()
    private lazy var loadMoreButton = NSButton(
        title: "Load \(Tuning.windowSnapshotPageSize) More",
        target: self,
        action: #selector(loadMoreWindowSnapshots)
    )
    private var isRenderingRows = false
    private var hasLoadedWindowSnapshots = false

    init(windowPresenter: SnapshotBrowserPresenter, sessionPresenter: SessionBrowserPresenter) {
        self.windowPresenter = windowPresenter
        self.sessionBrowser = SessionBrowserViewController(presenter: sessionPresenter)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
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
        addChild(sessionBrowser)
        sessionBrowser.view.translatesAutoresizingMaskIntoConstraints = false
        sessionBrowser.view.isHidden = true

        view.addSubview(modeControl)
        view.addSubview(windowPaneView)
        view.addSubview(sessionBrowser.view)

        NSLayoutConstraint.activate([
            modeControl.topAnchor.constraint(equalTo: view.topAnchor, constant: Theme.snapshotBrowserSpacing),
            modeControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.snapshotBrowserSpacing),
            modeControl.heightAnchor.constraint(equalToConstant: Theme.snapshotBrowserModeRowHeight)
        ])

        for pane in [windowPaneView, sessionBrowser.view] {
            NSLayoutConstraint.activate([
                pane.topAnchor.constraint(
                    equalTo: modeControl.bottomAnchor, constant: Theme.snapshotBrowserSpacing
                ),
                pane.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                pane.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                pane.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        loadWindowSnapshotsIfNeeded()
    }

    @objc private func modeChanged() {
        let showingSessions = modeControl.selectedSegment == 1
        windowPaneView.isHidden = showingSessions
        sessionBrowser.view.isHidden = !showingSessions
        if showingSessions {
            sessionBrowser.loadSessions()
        } else {
            loadWindowSnapshotsIfNeeded()
        }
    }

    private func loadWindowSnapshotsIfNeeded() {
        guard !hasLoadedWindowSnapshots else { return }
        hasLoadedWindowSnapshots = true
        windowPresenter.onRowsChanged = { [weak self] in self?.renderRows() }
        windowPresenter.loadWindowSnapshots()
        renderRows()
    }

    private func renderRows() {
        isRenderingRows = true
        defer { isRenderingRows = false }
        windowTableView.reloadData()
        tabTableView.reloadData()
        loadMoreButton.isEnabled = windowPresenter.canLoadMoreWindowSnapshots
        select(rowAt: windowPresenter.windowRows.firstIndex(where: \.isSelected), in: windowTableView)
        select(rowAt: windowPresenter.tabRows.firstIndex(where: \.isSelected), in: tabTableView)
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
        let buttons = makeButtonRow()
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
        windows.widthAnchor.constraint(equalToConstant: Theme.snapshotBrowserWindowPaneWidth).isActive = true

        let stack = NSStackView(views: [windows, tabs])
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
        tableView.allowsEmptySelection = false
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

    private func makeButtonRow() -> NSView {
        let restoreTab = NSButton(title: "Restore Tab", target: self, action: #selector(restoreTab))
        let restoreAll = NSButton(title: "Restore All", target: self, action: #selector(restoreAll))
        let close = NSButton(title: "Close", target: self, action: #selector(closeBrowser))
        close.keyEquivalent = "\u{1b}"

        let stack = NSStackView(views: [loadMoreButton, restoreTab, restoreAll, close])
        stack.spacing = Theme.snapshotBrowserSpacing
        stack.alignment = .centerY
        return stack
    }

    @objc private func loadMoreWindowSnapshots() {
        windowPresenter.loadMoreWindowSnapshots()
    }

    @objc private func restoreTab() {
        windowPresenter.restoreSelectedTab()
        closeBrowser()
    }

    @objc private func restoreAll() {
        windowPresenter.restoreSelectedWindow()
        closeBrowser()
    }

    @objc func closeBrowser() {
        presentingViewController?.dismiss(self)
    }
}

extension SnapshotBrowserViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        tableView === windowTableView ? windowPresenter.windowRows.count : windowPresenter.tabRows.count
    }
}

extension SnapshotBrowserViewController: NSTableViewDelegate {
    func tableViewSelectionDidChange(_ notification: Notification) {
        guard !isRenderingRows, let tableView = notification.object as? NSTableView,
              tableView.selectedRow >= 0 else { return }
        if tableView === windowTableView {
            windowPresenter.selectWindowSnapshot(at: tableView.selectedRow)
        } else {
            windowPresenter.selectTabSnapshot(at: tableView.selectedRow)
        }
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let cell = tableView.makeView(withIdentifier: SnapshotRowCellView.identifier, owner: self)
            as? SnapshotRowCellView ?? makeCell()
        cell.configure(title: text(in: tableView, column: tableColumn, row: row))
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
        let state = windowPresenter.tabRows[row]
        switch identifier {
        case ColumnIdentifier.name: return state.name
        case ColumnIdentifier.agent: return state.agentDisplayName
        case ColumnIdentifier.snapshot: return dateFormatter.string(from: state.createdAt)
        case ColumnIdentifier.lastActive: return state.lastActiveAt.map(dateFormatter.string(from:)) ?? "—"
        default: return ""
        }
    }
}
