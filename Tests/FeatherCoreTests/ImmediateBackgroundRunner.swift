import Foundation
@testable import FeatherCore

final class ImmediateBackgroundRunner: BackgroundRunning {
    func run(_ work: @escaping () -> Void) {
        work()
    }
}
