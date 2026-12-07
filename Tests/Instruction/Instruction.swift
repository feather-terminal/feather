import Execution

public protocol Instruction {
    @MainActor func run(in context: ExecutionContext) throws
}

public protocol ActionInstruction: Instruction {}

public protocol AssertionInstruction: Instruction {}

public protocol InstructionSectionInstruction: Instruction {}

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

    public init(index: Int, underlying: Error) {
        self.index = index
        self.underlying = underlying
    }

    public var description: String {
        "instruction at index \(index) failed: \(underlying)"
    }
}

public struct ActionListInstruction: ActionInstruction, InstructionSectionInstruction {
    let actions: [ActionInstruction]
    public init(_ actions: [ActionInstruction]) { self.actions = actions }
    public func run(in context: ExecutionContext) throws {
        for (index, action) in actions.enumerated() {
            do {
                try action.run(in: context)
            } catch {
                throw InstructionFailure(index: index, underlying: error)
            }
        }
    }
}

public struct AssertionListInstruction: AssertionInstruction, InstructionSectionInstruction {
    let assertions: [AssertionInstruction]
    public init(_ assertions: [AssertionInstruction]) { self.assertions = assertions }
    public func run(in context: ExecutionContext) throws {
        for (index, assertion) in assertions.enumerated() {
            do {
                try assertion.run(in: context)
            } catch {
                throw InstructionFailure(index: index, underlying: error)
            }
        }
    }
}
