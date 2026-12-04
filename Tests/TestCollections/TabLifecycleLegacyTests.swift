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
import Execution

struct TabLifecycleLegacyTests {
    @Test
    func openingASecondTabSelectsItAndStartsItInTheFirstTabsDirectory() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).workingDirectory = "/Users/tester/projects/feather"

        // When
        app.workspace.openTab()

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 1", "Tab 2"])
        #expect(app.sidebarRows.map(\.isSelected) == [false, true])
        #expect(app.session(ofTabAt: 1).startedDirectories == ["/Users/tester/projects/feather"])
    }

    @Test
    func launchingOpensNoTabs() {
        // Given
        let app = WorkspaceUnderTest()

        // When
        app.start()

        // Then
        #expect(app.workspace.tabCount == 0)
        #expect(app.sidebarRows.isEmpty)
        #expect(app.windowTitle == "Feather")
    }

    @Test
    func theFirstTabStartsInTheHomeDirectory() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()

        // When
        app.workspace.openTab()

        // Then
        #expect(app.session(ofTabAt: 0).startedDirectories == [WorkspaceUnderTest.homeDirectory])
    }

    @Test
    func quittingWithNoTabsOpenAsksNothing() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        var decision: Bool?

        // When
        app.workspace.requestQuit { decision = $0 }

        // Then
        #expect(decision == true)
        #expect(app.confirmationPresenter.prompts.isEmpty)
        #expect(app.store.listWindowSnapshots().isEmpty)
    }

    @Test
    func anHourlySnapshotWithNoTabsOpenWritesNothing() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()

        // When
        app.clock.advance(by: Tuning.snapshotInterval * 2)

        // Then
        #expect(app.store.listWindowSnapshots().isEmpty)
        #expect(app.store.listTabSnapshots().isEmpty)
    }

    @Test
    func clickingARowSwitchesTheSelectionAndTheWindowTitle() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.clickRow(at: 0)

        // Then
        #expect(app.sidebarRows.map(\.isSelected) == [true, false])
        #expect(app.windowTitle == "Feather — Tab 1")
    }

    @Test
    func renamingATabUpdatesItsRowAndRenamingItToBlankLeavesItAlone() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()

        // When
        app.renameTab(at: 0, to: "  notes  ")
        app.renameTab(at: 0, to: "   ")

        // Then
        #expect(app.sidebarRows.map(\.title) == ["notes"])
        #expect(app.windowTitle == "Feather — notes")
    }

    @Test
    func closingATabRemovesItOnlyWhenTheConfirmationIsAccepted() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let session = app.session(ofTabAt: 1)

        // When
        app.confirmationPresenter.answer = false
        app.closeTab(at: 1)

        // Then
        #expect(app.workspace.tabCount == 2)
        #expect(session.isTerminated == false)
        #expect(app.confirmationPresenter.prompts == [
            .init(message: "Close tab “Tab 2”?", detail: "The shell running in this tab will be terminated.")
        ])

        // When
        app.confirmationPresenter.answer = true
        app.closeTab(at: 1)

        // Then
        #expect(app.workspace.tabCount == 1)
        #expect(session.isTerminated)
    }

    @Test
    func closingTheActiveMiddleTabSelectsTheOneBeforeIt() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()
        app.clickRow(at: 1)

        // When
        app.closeTab(at: 1)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 1", "Tab 3"])
        #expect(app.sidebarRows.map(\.isSelected) == [true, false])
    }

    @Test
    func closingATabOtherThanTheActiveOneKeepsTheSelection() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.closeTab(at: 1)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 1", "Tab 3"])
        #expect(app.sidebarRows.map(\.isSelected) == [false, true])
    }

    @Test
    func closingTheFirstTabSelectsTheOneAfterIt() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.clickRow(at: 0)

        // When
        app.closeTab(at: 0)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 2"])
        #expect(app.sidebarRows.map(\.isSelected) == [true])
    }

    @Test
    func closingTheLastTabLeavesTheWindowOpenWithNoTabs() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()

        // When
        app.closeTab(at: 0)

        // Then
        #expect(app.workspace.tabCount == 0)
        #expect(app.sidebarRows.isEmpty)
        #expect(app.windowTitle == "Feather")
    }

    @Test
    func quittingAsksAboutEveryOpenTab() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        var decision: Bool?

        // When
        app.workspace.requestQuit { decision = $0 }

        // Then
        #expect(decision == true)
        #expect(app.confirmationPresenter.prompts.last == .init(
            message: "Close Feather?",
            detail: "2 tabs will be closed."
        ))
    }

    @Test
    func draggingATabToALaterPositionReordersTheSidebar() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.moveTab(fromIndex: 0, toIndex: 2)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 2", "Tab 3", "Tab 1"])
    }

    @Test
    func draggingATabToAnEarlierPositionReordersTheSidebar() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.moveTab(fromIndex: 2, toIndex: 0)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 3", "Tab 1", "Tab 2"])
    }

    @Test
    func theActiveTabStaysSelectedWhenAnotherTabIsDraggedPastIt() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.activateTab(at: 1) // "Tab 2"

        // When
        app.workspace.moveTab(fromIndex: 0, toIndex: 2) // drag "Tab 1" past "Tab 2"

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 2", "Tab 3", "Tab 1"])
        #expect(app.sidebarRows.map(\.isSelected) == [true, false, false])
    }

    @Test
    func draggingTheActiveTabItselfKeepsItSelectedAtItsNewPosition() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.openTab()
        app.workspace.activateTab(at: 0) // "Tab 1"

        // When
        app.workspace.moveTab(fromIndex: 0, toIndex: 2)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 2", "Tab 3", "Tab 1"])
        #expect(app.sidebarRows.map(\.isSelected) == [false, false, true])
    }

    @Test
    func droppingATabOnItsOwnPositionChangesNothing() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.moveTab(fromIndex: 1, toIndex: 1)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 1", "Tab 2"])
    }

    @Test
    func anOutOfRangeMoveIsIgnored() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()

        // When
        app.workspace.moveTab(fromIndex: 0, toIndex: 5)

        // Then
        #expect(app.sidebarRows.map(\.title) == ["Tab 1", "Tab 2"])
    }
}
