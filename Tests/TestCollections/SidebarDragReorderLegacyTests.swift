import AppKit
import Testing
@testable import Runtime
@testable import Tuning
@testable import Confirmations
@testable import SidebarModel
@testable import UIFontPreference
@testable import Shortcuts
@testable import AgentModel
@testable import AgentSessions
@testable import TabModel
@testable import TabController
@testable import Snapshots
@testable import Attention
@testable import Workspace
@testable import Settings
import Execution

/// Exercises the real `NSTableViewDataSource` drag-and-drop methods `SidebarViewController`
/// implements for tab reordering — not a reimplementation of the row-index math, the actual
/// production methods, driven through a real `NSPasteboard` round-trip. The one thing that can't
/// be simulated without a genuine user gesture is the OS-level drag session itself, so
/// `NSDraggingInfo` is a minimal fake (see `LegacyFakeDraggingInfo`) carrying a real pasteboard.
@MainActor
struct SidebarDragReorderLegacyTests {
    private func makeController(rowCount: Int) -> (SidebarViewController, NSTableView) {
        let controller = SidebarViewController()
        _ = controller.view // forces loadView()
        controller.render((0..<rowCount).map { index in
            SidebarRowState(tabId: UUID(), title: "Tab \(index + 1)", needsAttention: false, isSelected: false)
        })
        // A real-ish table view, wired to the controller's own dataSource, so setDropRow (called
        // from validateDrop) sees the right row count instead of logging an AppKit warning about
        // an out-of-range row on an unconfigured table view.
        let tableView = NSTableView()
        tableView.dataSource = controller
        tableView.addTableColumn(NSTableColumn(identifier: NSUserInterfaceItemIdentifier("title")))
        return (controller, tableView)
    }

    private func draggingInfo(forRow row: Int, using controller: SidebarViewController, tableView: NSTableView) -> NSDraggingInfo {
        let writer = controller.tableView(tableView, pasteboardWriterForRow: row)
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("test-drag-\(UUID().uuidString)"))
        pasteboard.clearContents()
        pasteboard.writeObjects([writer].compactMap { $0 })
        return LegacyFakeDraggingInfo(pasteboard: pasteboard)
    }

    @Test
    func draggingARowForwardReportsTheCorrectPostRemovalIndex() {
        let (controller, tableView) = makeController(rowCount: 3)
        var moved: (from: Int, to: Int)?
        controller.onRowMoved = { moved = ($0, $1) }

        let info = draggingInfo(forRow: 0, using: controller, tableView: tableView)
        let accepted = controller.tableView(tableView, acceptDrop: info, row: 2, dropOperation: .above)

        #expect(accepted == true)
        #expect(moved?.from == 0)
        #expect(moved?.to == 1)
    }

    @Test
    func draggingARowBackwardReportsTheProposedRowDirectly() {
        let (controller, tableView) = makeController(rowCount: 3)
        var moved: (from: Int, to: Int)?
        controller.onRowMoved = { moved = ($0, $1) }

        let info = draggingInfo(forRow: 2, using: controller, tableView: tableView)
        let accepted = controller.tableView(tableView, acceptDrop: info, row: 0, dropOperation: .above)

        #expect(accepted == true)
        #expect(moved?.from == 2)
        #expect(moved?.to == 0)
    }

    @Test
    func droppingARowBackOnItsOwnPositionIsRejected() {
        let (controller, tableView) = makeController(rowCount: 3)
        var moved: (from: Int, to: Int)?
        controller.onRowMoved = { moved = ($0, $1) }

        let info = draggingInfo(forRow: 1, using: controller, tableView: tableView)
        let accepted = controller.tableView(tableView, acceptDrop: info, row: 1, dropOperation: .above)

        #expect(accepted == false)
        #expect(moved == nil)
    }

    @Test
    func aDropWithNoPasteboardDataIsRejected() {
        let (controller, tableView) = makeController(rowCount: 3)
        var moved: (from: Int, to: Int)?
        controller.onRowMoved = { moved = ($0, $1) }

        let emptyPasteboard = NSPasteboard(name: NSPasteboard.Name("test-drag-\(UUID().uuidString)"))
        emptyPasteboard.clearContents()
        let info = LegacyFakeDraggingInfo(pasteboard: emptyPasteboard)

        let accepted = controller.tableView(tableView, acceptDrop: info, row: 1, dropOperation: .above)

        #expect(accepted == false)
        #expect(moved == nil)
    }

    @Test
    func validateDropAlwaysProposesAMove() {
        let (controller, tableView) = makeController(rowCount: 3)
        let info = draggingInfo(forRow: 0, using: controller, tableView: tableView)

        let aboveOperation = controller.tableView(
            tableView, validateDrop: info, proposedRow: 2, proposedDropOperation: .above
        )
        let onOperation = controller.tableView(
            tableView, validateDrop: info, proposedRow: 2, proposedDropOperation: .on
        )

        #expect(aboveOperation == .move)
        #expect(onOperation == .move)
    }
}
