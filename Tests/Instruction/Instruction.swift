import Execution

public protocol Instruction {
    func run(in context: ExecutionContext) throws
}

extension Array: Instruction where Element == Instruction {
    public func run(in context: ExecutionContext) throws {
        for (index, instruction) in enumerated() {
            do {
                try instruction.run(in: context)
            } catch {
                throw InstructionFailure(index: index, underlying: error)
            }
        }
    }
}

public struct InstructionFailure: Error, CustomStringConvertible {
    public let index: Int
    public let underlying: Error

    public var description: String {
        "instruction at index \(index) failed: \(underlying)"
    }
}
