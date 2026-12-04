import Foundation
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

public final class LegacyTestClock: Clock {
    private var currentDate: Date
    private var repeatingTasks: [RepeatingTask] = []

    public init(startingAt: Date) {
        currentDate = startingAt
    }

    public func now() -> Date {
        currentDate
    }

    public func scheduleRepeating(every interval: TimeInterval, _ tick: @escaping () -> Void) -> ScheduledTask {
        let task = RepeatingTask(interval: interval, nextFireAt: currentDate.addingTimeInterval(interval), tick: tick)
        repeatingTasks.append(task)
        return task
    }

    public func advance(by interval: TimeInterval) {
        let target = currentDate.addingTimeInterval(interval)
        while let due = nextDueTask(before: target) {
            currentDate = due.nextFireAt
            due.nextFireAt = due.nextFireAt.addingTimeInterval(due.interval)
            due.tick()
        }
        currentDate = target
    }

    private func nextDueTask(before target: Date) -> RepeatingTask? {
        repeatingTasks
            .filter { !$0.isCancelled && $0.nextFireAt <= target }
            .min { $0.nextFireAt < $1.nextFireAt }
    }
}

private final class RepeatingTask: ScheduledTask {
    let interval: TimeInterval
    var nextFireAt: Date
    let tick: () -> Void
    var isCancelled = false

    init(interval: TimeInterval, nextFireAt: Date, tick: @escaping () -> Void) {
        self.interval = interval
        self.nextFireAt = nextFireAt
        self.tick = tick
    }

    func cancel() {
        isCancelled = true
    }
}
