import Foundation

public protocol BackgroundRunning: AnyObject {
    func run(_ work: @escaping () -> Void)
}

public final class DispatchBackgroundRunner: BackgroundRunning {
    private let queue = DispatchQueue(label: "feather.background", qos: .utility)

    public init() {}

    public func run(_ work: @escaping () -> Void) {
        queue.async(execute: work)
    }
}
