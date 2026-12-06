import AppKit
import SidebarModel

public final class SidebarViewController: NSViewController {
    static let rowPasteboardType = NSPasteboard.PasteboardType("com.feather.sidebarRow")

    private let tableView = NSTableView()
    private let scrollView = NSScrollView()
    private var rows: [SidebarRowState] = []

    private var renamingRow: SidebarRowState?
    private var isRenameCancelled = false

    public var onRowClicked: ((Int) -> Void)?
    public var onCloseRequested: ((UUID) -> Void)?
    public var onRenamed: ((UUID, String) -> Void)?
    public var onRenameFinished: (() -> Void)?
    public var onRowMoved: ((Int, Int) -> Void)?

    override public func loadView() {
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("title"))
        column.resizingMask = .autoresizingMask

        tableView.addTableColumn(column)
        tableView.headerView = nil
        tableView.rowHeight = Theme.sidebarRowHeight
        tableView.style = .inset
        tableView.backgroundColor = Theme.sidebarBackground
        tableView.allowsEmptySelection = false
        tableView.allowsMultipleSelection = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.target = self
        tableView.action = #selector(rowClicked)
        tableView.doubleAction = #selector(rowDoubleClicked)
        tableView.registerForDraggedTypes([Self.rowPasteboardType])
        tableView.setDraggingSourceOperationMask(.move, forLocal: true)

        scrollView.documentView = tableView
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.scrollerStyle = .overlay
        scrollView.drawsBackground = true
        scrollView.backgroundColor = Theme.sidebarBackground
        view = scrollView
    }

    public func render(_ rows: [SidebarRowState]) {
        self.rows = rows
        tableView.reloadData()
        selectActiveRow()
    }

    public func selectActiveRow() {
        guard let selected = rows.firstIndex(where: { $0.isSelected }) else { return }
        tableView.selectRowIndexes(IndexSet(integer: selected), byExtendingSelection: false)
        tableView.scrollRowToVisible(selected)
    }

    public func beginRenamingSelectedRow() {
        guard let selected = rows.firstIndex(where: { $0.isSelected }) else { return }
        guard let cell = tableView.view(atColumn: 0, row: selected, makeIfNecessary: true) as? TabRowCellView else {
            return
        }
        renamingRow = rows[selected]
        isRenameCancelled = false
        cell.startEditing(delegate: self)
    }

    @objc private func rowClicked() {
        let row = tableView.clickedRow
        guard rows.indices.contains(row) else { return }
        onRowClicked?(row)
    }

    @objc private func rowDoubleClicked() {
        let row = tableView.clickedRow
        guard rows.indices.contains(row) else { return }
        onRowClicked?(row)
        DispatchQueue.main.async { [weak self] in self?.beginRenamingSelectedRow() }
    }
}

extension SidebarViewController: NSTableViewDataSource {
    public func numberOfRows(in tableView: NSTableView) -> Int {
        rows.count
    }

    public func tableView(_ tableView: NSTableView, pasteboardWriterForRow row: Int) -> NSPasteboardWriting? {
        let item = NSPasteboardItem()
        item.setString(String(row), forType: Self.rowPasteboardType)
        return item
    }

    public func tableView(
        _ tableView: NSTableView,
        validateDrop info: NSDraggingInfo,
        proposedRow row: Int,
        proposedDropOperation dropOperation: NSTableView.DropOperation
    ) -> NSDragOperation {
        redirectDropOntoARowToAnInsertionAboveIt(row, in: tableView, proposedBy: dropOperation)
        return .move
    }

    private func redirectDropOntoARowToAnInsertionAboveIt(
        _ row: Int,
        in tableView: NSTableView,
        proposedBy dropOperation: NSTableView.DropOperation
    ) {
        guard dropOperation == .on else { return }
        tableView.setDropRow(row, dropOperation: .above)
    }

    public func tableView(
        _ tableView: NSTableView,
        acceptDrop info: NSDraggingInfo,
        row: Int,
        dropOperation: NSTableView.DropOperation
    ) -> Bool {
        guard let rawRow = info.draggingPasteboard.pasteboardItems?.first?.string(forType: Self.rowPasteboardType),
              let fromIndex = Int(rawRow),
              rows.indices.contains(fromIndex)
        else { return false }

        let toIndex = indexAfterTheDraggedRowIsRemoved(insertingBefore: row, draggedFrom: fromIndex)
        guard toIndex != fromIndex else { return false }
        onRowMoved?(fromIndex, toIndex)
        return true
    }

    private func indexAfterTheDraggedRowIsRemoved(insertingBefore row: Int, draggedFrom fromIndex: Int) -> Int {
        fromIndex < row ? row - 1 : row
    }
}

extension SidebarViewController: NSTableViewDelegate {
    public func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let cell = tableView.makeView(withIdentifier: TabRowCellView.identifier, owner: self) as? TabRowCellView
            ?? makeCell()
        let state = rows[row]
        cell.configure(title: state.title, needsAttention: state.needsAttention)
        cell.onClose = { [weak self] in self?.onCloseRequested?(state.tabId) }
        return cell
    }

    private func makeCell() -> TabRowCellView {
        let cell = TabRowCellView()
        cell.identifier = TabRowCellView.identifier
        return cell
    }
}

extension SidebarViewController: NSTextFieldDelegate {
    public func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        guard commandSelector == #selector(NSResponder.cancelOperation(_:)) else { return false }
        isRenameCancelled = true
        view.window?.makeFirstResponder(nil)
        return true
    }

    public func controlTextDidEndEditing(_ notification: Notification) {
        guard let field = notification.object as? NSTextField, let row = renamingRow else { return }
        if isRenameCancelled {
            field.stringValue = row.title
        } else {
            onRenamed?(row.tabId, field.stringValue)
        }
        (field.superview as? TabRowCellView)?.stopEditing()
        renamingRow = nil
        isRenameCancelled = false
        onRenameFinished?()
    }
}
