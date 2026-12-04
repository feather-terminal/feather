import Foundation

public protocol BackgroundRunning: AnyObject {
    func run(_ work: @escaping @Sendable () -> Void)
}

public final class DispatchBackgroundRunner: BackgroundRunning {
    private let queue = DispatchQueue(label: "feather.background", qos: .utility)

    public init() {}

    public func run(_ work: @escaping @Sendable () -> Void) {
        queue.async(execute: work)
    }
}
