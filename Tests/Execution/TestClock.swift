import Foundation
@testable import Runtime

@MainActor
final class TestClock: Clock {
    private var currentDate: Date
    private var repeatingTasks: [RepeatingTask] = []

    init(startingAt: Date) {
        currentDate = startingAt
    }

    func now() -> Date {
        currentDate
    }

    func scheduleRepeating(
        every interval: TimeInterval,
        _ tick: @escaping @MainActor @Sendable () -> Void
    ) -> any ScheduledTask {
        let task = RepeatingTask(interval: interval, nextFireAt: currentDate.addingTimeInterval(interval), tick: tick)
        repeatingTasks.append(task)
        return task
    }

    func advance(by interval: TimeInterval) {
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

@MainActor
private final class RepeatingTask: ScheduledTask {
    let interval: TimeInterval
    var nextFireAt: Date
    let tick: @MainActor @Sendable () -> Void
    var isCancelled = false

    init(interval: TimeInterval, nextFireAt: Date, tick: @escaping @MainActor @Sendable () -> Void) {
        self.interval = interval
        self.nextFireAt = nextFireAt
        self.tick = tick
    }

    func cancel() {
        isCancelled = true
    }
}
