import AppKit
import FeatherSettings
import FeatherCore

final class SessionBrowserViewController: NSViewController {
    private struct Column {
        let identifier: String
        let title: String
        let width: CGFloat
    }

    private enum ColumnIdentifier {
        static let name = "name"
        static let agent = "agent"
        static let directory = "directory"
        static let lastActive = "lastActive"
    }

    private let presenter: SessionBrowserPresenter
    private let tableView = NSTableView()
    private let dateFormatter = SessionBrowserViewController.makeDateFormatter()
    private var isRenderingRows = false

    init(presenter: SessionBrowserPresenter) {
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
        view = NSView()

        let table = makeScrollView()
        let buttons = makeButtonRow()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(table)
        view.addSubview(buttons)

        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: view.topAnchor),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.snapshotBrowserSpacing),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.snapshotBrowserSpacing),
            table.bottomAnchor.constraint(equalTo: buttons.topAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.snapshotBrowserSpacing),
            buttons.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -Theme.snapshotBrowserSpacing),
            buttons.heightAnchor.constraint(
                equalToConstant: Theme.snapshotBrowserButtonRowHeight - 2 * Theme.snapshotBrowserSpacing
            )
        ])
    }

    func loadSessions() {
        presenter.onRowsChanged = { [weak self] in self?.renderRows() }
        presenter.loadSessions()
        renderRows()
    }

    private func renderRows() {
        isRenderingRows = true
        defer { isRenderingRows = false }
        tableView.reloadData()
        let index = presenter.sessionRows.firstIndex(where: \.isSelected)
        guard let index else {
            tableView.deselectAll(nil)
            return
        }
        tableView.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)
    }

    private func makeScrollView() -> NSScrollView {
        let columns = [
            Column(identifier: ColumnIdentifier.name, title: "Tab", width: Theme.snapshotBrowserNameColumnWidth),
            Column(identifier: ColumnIdentifier.agent, title: "Agent", width: Theme.snapshotBrowserAgentColumnWidth),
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
        for column in columns {
            tableView.addTableColumn(makeColumn(column))
        }
        tableView.rowHeight = Theme.sidebarRowHeight
        tableView.style = .inset
        tableView.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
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
        let restore = NSButton(title: "Restore", target: self, action: #selector(restoreSelectedSession))
        let close = NSButton(title: "Close", target: self, action: #selector(closeBrowser))
        close.keyEquivalent = "\u{1b}"

        let stack = NSStackView(views: [restore, close])
        stack.spacing = Theme.snapshotBrowserSpacing
        stack.alignment = .centerY
        return stack
    }

    @objc private func restoreSelectedSession() {
        presenter.restoreSelectedSession()
        closeBrowser()
    }

    @objc private func closeBrowser() {
        (parent as? SnapshotBrowserViewController)?.closeBrowser()
    }
}

extension SessionBrowserViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        presenter.sessionRows.count
    }
}

extension SessionBrowserViewController: NSTableViewDelegate {
    func tableViewSelectionDidChange(_ notification: Notification) {
        guard !isRenderingRows, tableView.selectedRow >= 0 else { return }
        presenter.selectSession(at: tableView.selectedRow)
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let cell = tableView.makeView(withIdentifier: SnapshotRowCellView.identifier, owner: self)
            as? SnapshotRowCellView ?? makeCell()
        cell.configure(title: text(column: tableColumn, row: row))
        return cell
    }

    private func makeCell() -> SnapshotRowCellView {
        let cell = SnapshotRowCellView()
        cell.identifier = SnapshotRowCellView.identifier
        return cell
    }

    private func text(column: NSTableColumn?, row: Int) -> String {
        guard let identifier = column?.identifier.rawValue else { return "" }
        let state = presenter.sessionRows[row]
        switch identifier {
        case ColumnIdentifier.name: return state.name
        case ColumnIdentifier.agent: return state.agentDisplayName
        case ColumnIdentifier.directory: return state.workingDirectory
        case ColumnIdentifier.lastActive: return state.lastActiveAt.map(dateFormatter.string(from:)) ?? "—"
        default: return ""
        }
    }
}
