import Testing
import InstructionRunner
import InstructionBuilder

/// Exercises the real `NSTableViewDataSource` drag-and-drop methods `SidebarViewController`
/// implements for tab reordering — not a reimplementation of the row-index math, the actual
/// production methods, driven through a real `NSPasteboard` round-trip. The one thing that can't
/// be simulated without a genuine user gesture is the OS-level drag session itself, so
/// `NSDraggingInfo` is a minimal fake (see `FakeDraggingInfo`) carrying a real pasteboard.
@MainActor
struct SidebarDragReorderTests {
    @Test
    func draggingARowForwardReportsTheCorrectPostRemovalIndex() throws {
        try run(
            givenWhen(
                createSidebarWithRowCount(3),
                createDraggingInfoForSidebarRowAtIndex(0),
                acceptSidebarDropAboveRow(2)
            ),
            then(
                assertThatSidebarRowMovedFromTo(0, 1)
            )
        )
    }

    @Test
    func draggingARowBackwardReportsTheProposedRowDirectly() throws {
        try run(
            givenWhen(
                createSidebarWithRowCount(3),
                createDraggingInfoForSidebarRowAtIndex(2),
                acceptSidebarDropAboveRow(0)
            ),
            then(
                assertThatSidebarRowMovedFromTo(2, 0)
            )
        )
    }

    @Test
    func droppingARowBackOnItsOwnPositionIsRejected() throws {
        try run(
            givenWhen(
                createSidebarWithRowCount(3),
                createDraggingInfoForSidebarRowAtIndex(1),
                acceptSidebarDropAboveRow(1)
            ),
            then(
                assertThatSidebarRowMovedCallbackNotCalled()
            )
        )
    }

    @Test
    func aDropWithNoPasteboardDataIsRejected() throws {
        try run(
            givenWhen(
                createSidebarWithRowCount(3),
                createEmptySidebarDraggingInfo(),
                acceptSidebarDropAboveRow(1)
            ),
            then(
                assertThatSidebarRowMovedCallbackNotCalled()
            )
        )
    }

    @Test
    func validateDropAlwaysProposesAMove() throws {
        try run(
            given(
                createSidebarWithRowCount(3),
                createDraggingInfoForSidebarRowAtIndex(0),
                validateSidebarDropAboveRow(2)
            ),
            then(
                assertThatSidebarDropValidationReturnsMove()
            ),
            when(
                validateSidebarDropOnRow(2)
            ),
            then(
                assertThatSidebarDropValidationReturnsMove()
            )
        )
    }
}
