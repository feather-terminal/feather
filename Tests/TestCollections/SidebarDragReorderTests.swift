import Testing
import InstructionRunner
import InstructionBuilder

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
