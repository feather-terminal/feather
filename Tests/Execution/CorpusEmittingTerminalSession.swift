import AppKit
import Foundation
@testable import TabController
@testable import TabModel
@testable import Terminal

public enum TerminalCorpusLimits {
    public static let maximumCorpusByteCount = 64 * 1024
    public static let emitterExecutablePath = "/bin/cat"
}

public struct TerminalCorpusRefusal: Error, CustomStringConvertible {
    public let description: String
}

public final class EmittedTerminalCorpus {
    private let directory: URL
    private(set) var fileURLsByCorpusIndex: [URL] = []

    public init() throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("feather-terminal-corpus-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    public func makeEmitterPipe() throws -> URL {
        let fileURL = directory.appendingPathComponent("corpus-\(fileURLsByCorpusIndex.count).fifo")
        guard mkfifo(fileURL.path, 0o600) == 0 else {
            throw TerminalCorpusRefusal(description: "could not create the emitter pipe at \(fileURL.path)")
        }
        fileURLsByCorpusIndex.append(fileURL)
        return fileURL
    }

    public func removeEverythingWritten() {
        try? FileManager.default.removeItem(at: directory)
    }
}

final class CorpusEmittingTerminalSession: TerminalSession {
    private let featherTerminalView: FeatherTerminalView
    private let emitterPipeURL: URL
    private var emitterDescriptor: Int32?
    private var bytesEmittedSoFar = 0

    private(set) var sentLines: [String] = []
    private(set) var startedDirectories: [String] = []
    private(set) var emitterExecutablePathUsed = ""
    private(set) var emitterArgumentsUsed: [String] = []

    init(featherTerminalView: FeatherTerminalView, emitterPipeURL: URL) {
        self.featherTerminalView = featherTerminalView
        self.emitterPipeURL = emitterPipeURL
    }

    func emit(_ bytes: [UInt8]) throws {
        guard !bytes.isEmpty else { return }
        guard bytesEmittedSoFar + bytes.count <= TerminalCorpusLimits.maximumCorpusByteCount else {
            throw TerminalCorpusRefusal(
                description: "refusing to emit \(bytes.count) more bytes; this tab has already emitted "
                    + "\(bytesEmittedSoFar) of a \(TerminalCorpusLimits.maximumCorpusByteCount) byte cap"
            )
        }
        let descriptor = try openedEmitterDescriptor()
        var written = 0
        try bytes.withUnsafeBufferPointer { buffer in
            while written < bytes.count {
                let result = write(descriptor, buffer.baseAddress! + written, bytes.count - written)
                if result > 0 {
                    written += result
                    continue
                }
                if errno == EAGAIN || errno == EINTR { continue }
                throw TerminalCorpusRefusal(description: "the emitter pipe rejected a write: errno \(errno)")
            }
        }
        bytesEmittedSoFar += written
    }

    private func openedEmitterDescriptor() throws -> Int32 {
        if let emitterDescriptor { return emitterDescriptor }
        for _ in 0..<200 {
            let descriptor = open(emitterPipeURL.path, O_WRONLY | O_NONBLOCK)
            if descriptor >= 0 {
                emitterDescriptor = descriptor
                return descriptor
            }
            guard errno == ENXIO else {
                throw TerminalCorpusRefusal(
                    description: "could not open the emitter pipe: errno \(errno)"
                )
            }
            usleep(5_000)
        }
        throw TerminalCorpusRefusal(description: "the emitter process never opened its end of the pipe")
    }

    var onBell: (() -> Void)? {
        get { featherTerminalView.onBell }
        set { featherTerminalView.onBell = newValue }
    }

    var onNotify: ((String) -> Void)? {
        get { featherTerminalView.onNotify }
        set { featherTerminalView.onNotify = newValue }
    }

    var onSessionEndingCommandTyped: (() -> Void)? {
        get { featherTerminalView.onSessionEndingCommandTyped }
        set { featherTerminalView.onSessionEndingCommandTyped = newValue }
    }

    var lastOutputAt: Date? { featherTerminalView.lastOutputAt }
    var lastInputAt: Date? { featherTerminalView.lastInputAt }
    var shellProcessIdentifier: Int32 { featherTerminalView.process?.shellPid ?? 0 }

    var isShellRunning: Bool {
        guard let process = featherTerminalView.process else { return false }
        return process.childfd >= 0 && process.shellPid > 0
    }

    var isForegroundCommandRunning = false
    var workingDirectory: String?

    func startShell(in directory: String) {
        startedDirectories.append(directory)
        workingDirectory = directory
        emitterExecutablePathUsed = TerminalCorpusLimits.emitterExecutablePath
        emitterArgumentsUsed = [emitterPipeURL.path]
        featherTerminalView.startProcess(
            executable: TerminalCorpusLimits.emitterExecutablePath,
            args: [emitterPipeURL.path]
        )
    }

    func sendLine(_ text: String) {
        sentLines.append(text)
    }

    func terminate() {
        if let emitterDescriptor {
            close(emitterDescriptor)
            self.emitterDescriptor = nil
        }
        featherTerminalView.terminateProcessTree()
    }
}

final class CorpusEmittingTerminalSessionFactory: TerminalSessionFactory {
    private let corpus: EmittedTerminalCorpus
    private(set) var madeSessions: [CorpusEmittingTerminalSession] = []
    private(set) var refusals: [String] = []

    init(corpus: EmittedTerminalCorpus) {
        self.corpus = corpus
    }

    func makeTerminalSession() -> TerminalSession {
        let view = FeatherTerminalView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        let pipeURL: URL
        do {
            pipeURL = try corpus.makeEmitterPipe()
        } catch {
            refusals.append("\(error)")
            pipeURL = URL(fileURLWithPath: "/dev/null")
        }
        let session = CorpusEmittingTerminalSession(featherTerminalView: view, emitterPipeURL: pipeURL)
        madeSessions.append(session)
        return session
    }

    func recordRefusal(_ refusal: String) {
        refusals.append(refusal)
    }
}
