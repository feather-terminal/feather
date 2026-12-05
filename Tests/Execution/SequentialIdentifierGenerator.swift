import Foundation
@testable import Runtime

final class SequentialIdentifierGenerator: IdentifierGenerator {
    init() {}

    private var issuedCount = 0

    func nextIdentifier() -> UUID {
        issuedCount += 1
        return UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", issuedCount))!
    }
}
