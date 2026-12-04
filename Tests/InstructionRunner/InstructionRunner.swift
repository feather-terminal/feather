import Instruction
import Execution

public enum InstructionRunner {
    public static func run(_ instructions: [Instruction]) throws {
        let context = ExecutionContext()
        try instructions.run(in: context)
    }
}
