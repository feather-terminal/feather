import Foundation

public protocol IdentifierGenerator {
    func nextIdentifier() -> UUID
}

public struct RandomIdentifierGenerator: IdentifierGenerator {
    public init() {}

    public func nextIdentifier() -> UUID {
        UUID()
    }
}
