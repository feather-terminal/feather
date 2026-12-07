import Instruction
import Execution

@MainActor
public func run(_ instructions: InstructionSectionInstruction...) throws {
    try run(instructions)
}

@MainActor
func run(_ instructions: [InstructionSectionInstruction]) throws {
    let context = ExecutionContext()
    for (index, list) in instructions.enumerated() {
        do {
            try list.run(in: context)
        } catch {
            throw InstructionFailure(index: index, underlying: error)
        }
    }
}
