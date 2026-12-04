import Foundation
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

struct AttentionLegacyTests {
    private static let claudeSession = ClaudeSession(
        sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc",
        workingDirectory: "/Users/tester/projects/notes",
        transcriptPath: "/Users/tester/.claude/projects/-Users-tester/874c2fd1.jsonl"
    )

    @Test
    func aCommandRunningAcrossTwoPollsFlagsTheTabAndNotifiesOnce() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)
        background.isForegroundCommandRunning = true

        // When
        app.clock.advance(by: Tuning.commandPollInterval)
        background.isForegroundCommandRunning = false
        app.clock.advance(by: Tuning.commandPollInterval)

        // Then
        #expect(app.notifier.postedNotifications.map(\.body) == ["A command finished."])
        #expect(app.sidebarRows.map(\.needsAttention) == [true, false])
    }

    @Test
    func aCommandThatStartsAndEndsBetweenTwoPollsIsNotReported() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)

        // When
        background.isForegroundCommandRunning = true
        background.isForegroundCommandRunning = false
        app.clock.advance(by: Tuning.commandPollInterval * 2)

        // Then
        #expect(app.notifier.postedNotifications.isEmpty)
        #expect(app.sidebarRows.map(\.needsAttention) == [false, false])
    }

    @Test
    func aRunningCommandThatGoesQuietIsReportedExactlyOnce() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)
        background.isForegroundCommandRunning = true
        background.lastOutputAt = WorkspaceUnderTest.startDate.addingTimeInterval(5)

        // When
        app.clock.advance(by: Tuning.commandPollInterval * 4)

        // Then
        #expect(app.notifier.postedNotifications.map(\.body) == ["Waiting for input."])
    }

    @Test
    func aRunningCommandStillProducingOutputIsNotReported() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)
        background.isForegroundCommandRunning = true

        // When
        for _ in 0..<4 {
            background.lastOutputAt = app.clock.now()
            app.clock.advance(by: Tuning.commandPollInterval)
        }

        // Then
        #expect(app.notifier.postedNotifications.isEmpty)
    }

    @Test
    func aBellAndANotificationEscapeEachPostANotification() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)

        // When
        background.onBell?()
        app.clock.advance(by: Tuning.attentionDebounce)
        background.onNotify?("Build finished")

        // Then
        #expect(app.notifier.postedNotifications.map(\.body) == [
            "The terminal is asking for attention.",
            "Build finished"
        ])
        #expect(app.notifier.postedNotifications.map(\.title) == ["Tab 1", "Tab 1"])
    }

    @Test
    func repeatedAttentionWithinTheDebounceIsReportedOnce() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)

        // When
        background.onBell?()
        background.onBell?()

        // Then
        #expect(app.notifier.postedNotifications.count == 1)
    }

    @Test
    func theTabYouAreLookingAtIsNeitherFlaggedNorNotified() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()

        // When
        app.session(ofTabAt: 0).onBell?()

        // Then
        #expect(app.notifier.postedNotifications.isEmpty)
        #expect(app.sidebarRows.map(\.needsAttention) == [false])
    }

    @Test
    func everyTabIsFlaggedWhileTheApplicationIsInTheBackground() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.isApplicationFocused = false

        // When
        app.session(ofTabAt: 0).onBell?()

        // Then
        #expect(app.sidebarRows.map(\.needsAttention) == [true])
    }

    @Test
    func focusingAFlaggedTabClearsItsDot() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        app.session(ofTabAt: 0).onBell?()

        // When
        app.clickRow(at: 0)

        // Then
        #expect(app.sidebarRows.map(\.needsAttention) == [false, false])
    }

    @Test
    func enteringATabStopsTheQuietTimerForOutputAlreadyOnScreen() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)
        background.isForegroundCommandRunning = true
        app.clock.advance(by: Tuning.commandNotifyThreshold)
        background.lastOutputAt = app.clock.now()

        // When
        app.clickRow(at: 0)
        app.clickRow(at: 1)
        app.clock.advance(by: Tuning.commandPollInterval * 4)

        // Then
        #expect(app.notifier.postedNotifications.isEmpty)
        #expect(app.sidebarRows.map(\.needsAttention) == [false, false])
    }

    @Test
    func leavingATabRearmsTheQuietTimerForOutputArrivingAfterTheVisit() {
        // Given
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.workspace.openTab()
        let background = app.session(ofTabAt: 0)
        background.isForegroundCommandRunning = true
        app.clock.advance(by: Tuning.commandNotifyThreshold)
        background.lastOutputAt = app.clock.now()
        app.clickRow(at: 0)
        app.clickRow(at: 1)

        // When
        background.lastOutputAt = app.clock.now().addingTimeInterval(1)
        app.clock.advance(by: Tuning.commandPollInterval * 4)

        // Then
        #expect(app.notifier.postedNotifications.map(\.body) == ["Waiting for input."])
        #expect(app.sidebarRows.map(\.needsAttention) == [true, false])
    }

    @Test
    func aResumedClaudeTabStaysQuietUntilItHasBeenVisited() throws {
        // Given
        let app = try appWithARestoredClaudeTab()
        app.clickRow(at: 0)
        let restored = app.session(ofTabAt: 1)

        // When
        restored.isForegroundCommandRunning = true
        restored.lastOutputAt = app.clock.now().addingTimeInterval(1)
        app.clock.advance(by: Tuning.commandPollInterval * 4)

        // Then
        #expect(app.notifier.postedNotifications.isEmpty)
        #expect(app.sidebarRows.map(\.needsAttention) == [false, false])
    }

    @Test
    func aResumedClaudeTabAsksForAttentionOnceItHasBeenVisited() throws {
        // Given
        let app = try appWithARestoredClaudeTab()
        app.clickRow(at: 0)
        app.clickRow(at: 1)
        app.clickRow(at: 0)
        let restored = app.session(ofTabAt: 1)

        // When
        restored.isForegroundCommandRunning = true
        restored.lastOutputAt = app.clock.now().addingTimeInterval(1)
        app.clock.advance(by: Tuning.commandPollInterval * 4)

        // Then
        #expect(app.notifier.postedNotifications.map(\.body) == ["Waiting for input."])
        #expect(app.sidebarRows.map(\.needsAttention) == [false, true])
    }

    private func appWithARestoredClaudeTab() throws -> WorkspaceUnderTest {
        let app = WorkspaceUnderTest()
        app.start()
        app.workspace.openTab()
        app.session(ofTabAt: 0).shellProcessIdentifier = 4242
        app.claudeSessionReader.sessionsByShellProcessIdentifier[4242] = Self.claudeSession
        app.claudeSessionReader.transcriptPathsThatExist = [Self.claudeSession.transcriptPath]
        app.closeTab(at: 0)
        app.workspace.openTab()
        try app.restorer.restoreTab(tabSnapshotId: app.store.listTabSnapshots()[0].id)
        return app
    }
}
