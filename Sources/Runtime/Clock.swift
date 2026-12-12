import Foundation

@MainActor
public protocol ScheduledTask: AnyObject {
    func cancel()
}

@MainActor
public protocol Clock: AnyObject {
    func now() -> Date
    func scheduleRepeating(
        every interval: TimeInterval,
        _ tick: @escaping @MainActor @Sendable () -> Void
    ) -> any ScheduledTask
}

public final class SystemClock: Clock {
    public init() {}

    public func now() -> Date {
        Date()
    }

    public func scheduleRepeating(
        every interval: TimeInterval,
        _ tick: @escaping @MainActor @Sendable () -> Void
    ) -> any ScheduledTask {
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            runTickOnTheRunLoopThatScheduledIt(tick)
        }
        return TimerScheduledTask(timer: timer)
    }
}

private func runTickOnTheRunLoopThatScheduledIt(_ tick: @escaping @MainActor @Sendable () -> Void) {
    MainActor.assumeIsolated(tick)
}

private final class TimerScheduledTask: ScheduledTask {
    private let timer: Timer

    init(timer: Timer) {
        self.timer = timer
    }

    func cancel() {
        timer.invalidate()
    }
}
