import Foundation

public protocol ScheduledTask: AnyObject {
    func cancel()
}

public protocol Clock: AnyObject {
    func now() -> Date
    func scheduleRepeating(every interval: TimeInterval, _ tick: @escaping @Sendable () -> Void) -> any ScheduledTask
}

public final class SystemClock: Clock {
    public init() {}

    public func now() -> Date {
        Date()
    }

    public func scheduleRepeating(every interval: TimeInterval, _ tick: @escaping @Sendable () -> Void) -> any ScheduledTask {
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in tick() }
        return TimerScheduledTask(timer: timer)
    }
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
