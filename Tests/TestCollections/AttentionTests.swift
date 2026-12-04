import Testing
import InstructionRunner
import InstructionBuilder

struct AttentionTests {
    @Test
    func aCommandRunningAcrossTwoPollsFlagsTheTabAndNotifiesOnce() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            setTabForegroundCommandNotRunningAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            expectPostedNotifications([
                expectNotification(title: "Tab 1", body: "A command finished.")
            ]),
            expectTabsAttention([true, false])
        ])
    }

    @Test
    func aCommandThatStartsAndEndsBetweenTwoPollsIsNotReported() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            setTabForegroundCommandNotRunningAtIndex(0),
            advanceClockByCommandPollIntervals(2),
            expectPostedNotifications([]),
            expectTabsAttention([false, false])
        ])
    }

    @Test
    func aRunningCommandThatGoesQuietIsReportedExactlyOnce() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            setTabLastOutputTimeAtIndex(0, offset: 5),
            advanceClockByCommandPollIntervals(4),
            expectPostedNotifications([
                expectNotification(title: "Tab 1", body: "Waiting for input.")
            ])
        ])
    }

    @Test
    func aRunningCommandStillProducingOutputIsNotReported() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            setTabLastOutputTimeToNowAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            setTabLastOutputTimeToNowAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            setTabLastOutputTimeToNowAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            setTabLastOutputTimeToNowAtIndex(0),
            advanceClockByCommandPollIntervals(1),
            expectPostedNotifications([])
        ])
    }

    @Test
    func aBellAndANotificationEscapeEachPostANotification() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            triggerTabBellAtIndex(0),
            advanceClockByAttentionDebounces(1),
            triggerTabNotifyAtIndex(0, message: "Build finished"),
            expectPostedNotifications([
                expectNotification(title: "Tab 1", body: "The terminal is asking for attention."),
                expectNotification(title: "Tab 1", body: "Build finished")
            ])
        ])
    }

    @Test
    func repeatedAttentionWithinTheDebounceIsReportedOnce() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            triggerTabBellAtIndex(0),
            triggerTabBellAtIndex(0),
            expectPostedNotifications([
                expectNotification(title: "Tab 1", body: "The terminal is asking for attention.")
            ])
        ])
    }

    @Test
    func theTabYouAreLookingAtIsNeitherFlaggedNorNotified() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            triggerTabBellAtIndex(0),
            expectPostedNotifications([]),
            expectTabsAttention([false])
        ])
    }

    @Test
    func everyTabIsFlaggedWhileTheApplicationIsInTheBackground() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            unfocusApplication(),
            triggerTabBellAtIndex(0),
            expectTabsAttention([true])
        ])
    }

    @Test
    func focusingAFlaggedTabClearsItsDot() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            triggerTabBellAtIndex(0),
            clickTabAtIndex(0),
            expectTabsAttention([false, false])
        ])
    }

    @Test
    func enteringATabStopsTheQuietTimerForOutputAlreadyOnScreen() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            advanceClockByCommandNotifyThresholds(1),
            setTabLastOutputTimeToNowAtIndex(0),
            clickTabAtIndex(0),
            clickTabAtIndex(1),
            advanceClockByCommandPollIntervals(4),
            expectPostedNotifications([]),
            expectTabsAttention([false, false])
        ])
    }

    @Test
    func leavingATabRearmsTheQuietTimerForOutputArrivingAfterTheVisit() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            openTab(),
            setTabForegroundCommandRunningAtIndex(0),
            advanceClockByCommandNotifyThresholds(1),
            setTabLastOutputTimeToNowAtIndex(0),
            clickTabAtIndex(0),
            clickTabAtIndex(1),
            setTabLastOutputTimeAtIndex(0, offsetFromNow: 1),
            advanceClockByCommandPollIntervals(4),
            expectPostedNotifications([
                expectNotification(title: "Tab 1", body: "Waiting for input.")
            ]),
            expectTabsAttention([true, false])
        ])
    }

    @Test
    func aResumedClaudeTabStaysQuietUntilItHasBeenVisited() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            saveAndRestoreTabWithClaudeSessionWithTranscriptAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            clickTabAtIndex(0),
            setTabForegroundCommandRunningAtIndex(1),
            setTabLastOutputTimeAtIndex(1, offsetFromNow: 1),
            advanceClockByCommandPollIntervals(4),
            expectPostedNotifications([]),
            expectTabsAttention([false, false])
        ])
    }

    @Test
    func aResumedClaudeTabAsksForAttentionOnceItHasBeenVisited() throws {
        try InstructionRunner.run([
            startApplication(),
            openTab(),
            setTabShellProcessIdentifierAtIndex(0, to: 4242),
            saveAndRestoreTabWithClaudeSessionWithTranscriptAtIndex(0, sessionId: "874c2fd1-6528-4160-8452-d655ecd863cc", workingDirectory: "/Users/tester/projects/notes"),
            clickTabAtIndex(0),
            clickTabAtIndex(1),
            clickTabAtIndex(0),
            setTabForegroundCommandRunningAtIndex(1),
            setTabLastOutputTimeAtIndex(1, offsetFromNow: 1),
            advanceClockByCommandPollIntervals(4),
            expectPostedNotifications([
                expectNotification(title: "Tab 1", body: "Waiting for input.")
            ]),
            expectTabsAttention([false, true])
        ])
    }
}
