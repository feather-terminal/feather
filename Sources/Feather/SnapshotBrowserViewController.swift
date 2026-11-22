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
        static let snapshot = "snapshot"
        static let lastActive = "lastActive"
    }

    private let presenter: SnapshotBrowserPresenter
    private let windowTableView = NSTableView()
    private let tabTableView = NSTableView()
    private let dateFormatter = SnapshotBrowserViewController.makeDateFormatter()
    private lazy var loadMoreButton = NSButton(
        title: "Load \(Tuning.windowSnapshotPageSize) More",
        target: self,
        action: #selector(loadMoreWindowSnapshots)
    )
    private var isRenderingRows = false

    init(presenter: SnapshotBrowserPresenter) {
        self.presenter = presenter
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

        let tables = makeSplitView()
        let buttons = makeButtonRow()
        view.addSubview(tables)
        view.addSubview(buttons)

        NSLayoutConstraint.activate([
            tables.topAnchor.constraint(equalTo: view.topAnchor, constant: Theme.snapshotBrowserSpacing),
            tables.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.snapshotBrowserSpacing),
            tables.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.snapshotBrowserSpacing),
            tables.bottomAnchor.constraint(equalTo: buttons.topAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.snapshotBrowserSpacing),
            buttons.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.heightAnchor.constraint(
                equalToConstant: Theme.snapshotBrowserButtonRowHeight - 2 * Theme.snapshotBrowserSpacing
            )
        ])
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        presenter.onRowsChanged = { [weak self] in self?.renderRows() }
        presenter.loadWindowSnapshots()
        renderRows()
    }

    private func renderRows() {
        isRenderingRows = true
        defer { isRenderingRows = false }
        windowTableView.reloadData()
        tabTableView.reloadData()
        loadMoreButton.isEnabled = presenter.canLoadMoreWindowSnapshots
        select(rowAt: presenter.windowRows.firstIndex(where: \.isSelected), in: windowTableView)
        select(rowAt: presenter.tabRows.firstIndex(where: \.isSelected), in: tabTableView)
    }

    private func select(rowAt index: Int?, in tableView: NSTableView) {
        guard let index else {
            tableView.deselectAll(nil)
            return
        }
        tableView.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)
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
        presenter.loadMoreWindowSnapshots()
    }

    @objc private func restoreTab() {
        presenter.restoreSelectedTab()
        closeBrowser()
    }

    @objc private func restoreAll() {
        presenter.restoreSelectedWindow()
        closeBrowser()
    }

    @objc private func closeBrowser() {
        presentingViewController?.dismiss(self)
    }
}

extension SnapshotBrowserViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        tableView === windowTableView ? presenter.windowRows.count : presenter.tabRows.count
    }
}

extension SnapshotBrowserViewController: NSTableViewDelegate {
    func tableViewSelectionDidChange(_ notification: Notification) {
        guard !isRenderingRows, let tableView = notification.object as? NSTableView,
              tableView.selectedRow >= 0 else { return }
        if tableView === windowTableView {
            presenter.selectWindowSnapshot(at: tableView.selectedRow)
        } else {
            presenter.selectTabSnapshot(at: tableView.selectedRow)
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
            let state = presenter.windowRows[row]
            switch identifier {
            case ColumnIdentifier.when: return dateFormatter.string(from: state.createdAt)
            case ColumnIdentifier.tabs: return "\(state.tabCount)"
            default: return ""
            }
        }
        let state = presenter.tabRows[row]
        switch identifier {
        case ColumnIdentifier.name: return state.name
        case ColumnIdentifier.snapshot: return dateFormatter.string(from: state.createdAt)
        case ColumnIdentifier.lastActive: return state.lastActiveAt.map(dateFormatter.string(from:)) ?? "—"
        default: return ""
        }
    }
}
