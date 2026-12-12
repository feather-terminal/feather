import Foundation

public struct TerminalCorpusGenerator {
    private static let bell: UInt8 = 0x07
    private static let escape: UInt8 = 0x1b
    private static let stringTerminator: [UInt8] = [0x1b, 0x5c]

    private static let notificationOscCodes = ["9", "777"]
    private static let otherOscCodes = ["0", "1", "2", "7", "8", "52", "4"]
    private static let csiFinalBytes: [UInt8] = Array("mHJKhlnrABCDsuqXPL@".utf8)
    private static let privateModes = ["?1049", "?25", "?1000", "?1006", "?2004", "?12", "?1"]

    public init() {}

    public func corpus(seed: UInt64, sequenceCount: Int) -> [UInt8] {
        var randomness = FuzzRandomness(seed: seed)
        var bytes: [UInt8] = []
        for _ in 0..<sequenceCount {
            bytes.append(contentsOf: nextSequence(using: &randomness))
        }
        return bytes
    }

    private func nextSequence(using randomness: inout FuzzRandomness) -> [UInt8] {
        switch randomness.index(upTo: 100) {
        case 0..<22:
            return [Self.bell]
        case 22..<34:
            return notificationOsc(using: &randomness)
        case 34..<46:
            return otherOsc(using: &randomness)
        case 46..<62:
            return csi(using: &randomness)
        case 62..<70:
            return privateModeToggle(using: &randomness)
        case 70..<78:
            return printableRun(using: &randomness)
        case 78..<84:
            return c0Control(using: &randomness)
        case 84..<90:
            return deviceControlString(using: &randomness)
        case 90..<95:
            return malformedOsc(using: &randomness)
        default:
            return rawBytes(using: &randomness)
        }
    }

    private func terminator(using randomness: inout FuzzRandomness) -> [UInt8] {
        randomness.index(upTo: 2) == 0 ? [Self.bell] : Self.stringTerminator
    }

    private func notificationOsc(using randomness: inout FuzzRandomness) -> [UInt8] {
        let code = Self.notificationOscCodes[randomness.index(upTo: Self.notificationOscCodes.count)]
        let payload = code == "777" ? "notify;Fuzzed;body" : "Fuzzed message"
        return [Self.escape, 0x5d] + Array("\(code);\(payload)".utf8) + terminator(using: &randomness)
    }

    private func otherOsc(using randomness: inout FuzzRandomness) -> [UInt8] {
        let code = Self.otherOscCodes[randomness.index(upTo: Self.otherOscCodes.count)]
        let payload = "fuzz-\(randomness.index(upTo: 10_000))"
        return [Self.escape, 0x5d] + Array("\(code);\(payload)".utf8) + terminator(using: &randomness)
    }

    private func csi(using randomness: inout FuzzRandomness) -> [UInt8] {
        let parameterCount = randomness.index(upTo: 4)
        let parameters = (0..<parameterCount)
            .map { _ in String(randomness.index(upTo: 400)) }
            .joined(separator: ";")
        let final = Self.csiFinalBytes[randomness.index(upTo: Self.csiFinalBytes.count)]
        return [Self.escape, 0x5b] + Array(parameters.utf8) + [final]
    }

    private func privateModeToggle(using randomness: inout FuzzRandomness) -> [UInt8] {
        let mode = Self.privateModes[randomness.index(upTo: Self.privateModes.count)]
        let final: UInt8 = randomness.index(upTo: 2) == 0 ? 0x68 : 0x6c
        return [Self.escape, 0x5b] + Array(mode.utf8) + [final]
    }

    private func printableRun(using randomness: inout FuzzRandomness) -> [UInt8] {
        let length = 1 + randomness.index(upTo: 40)
        return (0..<length).map { _ in UInt8(0x20 + randomness.index(upTo: 95)) }
    }

    private func c0Control(using randomness: inout FuzzRandomness) -> [UInt8] {
        let controls: [UInt8] = [0x08, 0x09, 0x0a, 0x0d, 0x0b, 0x0c, 0x0e, 0x0f, 0x05]
        return [controls[randomness.index(upTo: controls.count)]]
    }

    private func deviceControlString(using randomness: inout FuzzRandomness) -> [UInt8] {
        let payload = "q\(randomness.index(upTo: 100))"
        return [Self.escape, 0x50] + Array(payload.utf8) + Self.stringTerminator
    }

    private func malformedOsc(using randomness: inout FuzzRandomness) -> [UInt8] {
        let code = randomness.index(upTo: 100_000)
        return [Self.escape, 0x5d] + Array("\(code);unterminated".utf8)
    }

    private func rawBytes(using randomness: inout FuzzRandomness) -> [UInt8] {
        let length = 1 + randomness.index(upTo: 8)
        return (0..<length).map { _ in UInt8(randomness.index(upTo: 256)) }
    }
}
