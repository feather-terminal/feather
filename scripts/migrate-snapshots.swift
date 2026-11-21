import Foundation

struct Options {
    let root: URL
    let apply: Bool
    let backup: Bool
}

func parseOptions() -> Options {
    var root: URL?
    var apply = false
    var backup = true
    for argument in CommandLine.arguments.dropFirst() {
        switch argument {
        case "--apply":
            apply = true
        case "--no-backup":
            backup = false
        default:
            root = URL(fileURLWithPath: (argument as NSString).expandingTildeInPath)
        }
    }
    let home = FileManager.default.homeDirectoryForCurrentUser
    return Options(root: root ?? home.appendingPathComponent("feather_sessions"), apply: apply, backup: backup)
}

let options = parseOptions()
let fileManager = FileManager.default

var problems = 0

func report(_ message: String) {
    problems += 1
    print("! \(message)")
}

func note(_ message: String) {
    print("  \(message)")
}

func isFeatherRunning() -> Bool {
    let pipe = Pipe()
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/ps")
    process.arguments = ["-Ao", "command"]
    process.standardOutput = pipe
    process.standardError = FileHandle.nullDevice
    guard (try? process.run()) != nil else { return true }
    let output = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    guard process.terminationStatus == 0, let commands = String(data: output, encoding: .utf8) else { return true }
    return commands
        .split(separator: "\n")
        .contains { $0.hasSuffix("Feather.app/Contents/MacOS/Feather") }
}

func trimmingTrailingBlanks(_ history: String) -> String {
    history
        .split(separator: "\n", omittingEmptySubsequences: false)
        .map { line -> Substring in
            var end = line.endIndex
            while end > line.startIndex {
                let previous = line.index(before: end)
                guard line[previous] == " " || line[previous] == "\t" else { break }
                end = previous
            }
            return line[line.startIndex..<end]
        }
        .joined(separator: "\n")
}

func childURLs(of directory: URL) -> [URL] {
    let contents = try? fileManager.contentsOfDirectory(
        at: directory,
        includingPropertiesForKeys: nil,
        options: [.skipsHiddenFiles]
    )
    return (contents ?? []).sorted { $0.lastPathComponent < $1.lastPathComponent }
}

func childDirectories(of directory: URL) -> [URL] {
    childURLs(of: directory).filter { url in
        var isDirectory: ObjCBool = false
        fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory)
        return isDirectory.boolValue
    }
}

func snapshotIdInFileName(of url: URL) -> String? {
    let name = url.deletingPathExtension().lastPathComponent
    let parts = name.split(separator: "_", maxSplits: 1)
    guard parts.count == 2, UUID(uuidString: String(parts[0])) != nil else { return nil }
    return String(parts[0])
}

func jsonObject(at url: URL) -> [String: Any]? {
    guard let data = fileManager.contents(atPath: url.path),
          let object = try? JSONSerialization.jsonObject(with: data) else { return nil }
    return object as? [String: Any]
}

func jsonData(of object: [String: Any]) -> Data? {
    try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
}

func writeVerified(_ data: Data, to url: URL) -> Bool {
    guard options.apply else { return true }
    do {
        try data.write(to: url, options: .atomic)
    } catch {
        report("could not write \(url.lastPathComponent): \(error)")
        return false
    }
    guard fileManager.contents(atPath: url.path) == data else {
        report("\(url.lastPathComponent) did not read back as written")
        return false
    }
    return true
}

func removeFile(at url: URL) -> Bool {
    guard options.apply else { return true }
    do {
        try fileManager.removeItem(at: url)
        return true
    } catch {
        report("could not delete \(url.lastPathComponent): \(error)")
        return false
    }
}

func takeBackup() -> Bool {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd'T'HH-mm-ss"
    formatter.locale = Locale(identifier: "en_US_POSIX")
    let destination = options.root
        .deletingLastPathComponent()
        .appendingPathComponent("\(options.root.lastPathComponent).backup-\(formatter.string(from: Date()))")
    do {
        try fileManager.copyItem(at: options.root, to: destination)
    } catch {
        report("could not back up to \(destination.path): \(error)")
        return false
    }
    note("backed up to \(destination.path)")
    return true
}

guard fileManager.fileExists(atPath: options.root.path) else {
    print("! no snapshot store at \(options.root.path)")
    exit(1)
}

guard !isFeatherRunning() else {
    print("! Feather is running, or ps could not say — quit it first, it writes and collects snapshots underneath this script")
    exit(1)
}

print(options.apply ? "migrating \(options.root.path)" : "dry run over \(options.root.path) — pass --apply to write")

if options.apply, options.backup, !takeBackup() {
    exit(1)
}

let tabsDirectory = options.root.appendingPathComponent("tab_snapshots")
let contentDirectory = options.root.appendingPathComponent("tab_content_snapshots")

var tabObjects: [URL: [String: Any]] = [:]
for directory in childDirectories(of: tabsDirectory) {
    for url in childURLs(of: directory) where url.pathExtension == "json" {
        guard let object = jsonObject(at: url) else {
            report("unreadable tab snapshot \(url.lastPathComponent), left alone")
            continue
        }
        tabObjects[url] = object
    }
}

var tabURLsByContentId: [String: [URL]] = [:]
for (url, object) in tabObjects {
    guard let contentSnapshotId = object["contentSnapshotId"] as? String else {
        report("tab snapshot \(url.lastPathComponent) names no content snapshot, left alone")
        continue
    }
    tabURLsByContentId[contentSnapshotId, default: []].append(url)
}

var injectedTabs = 0
var convertedContent = 0
var reclaimedConversions = 0

func inject(workingDirectory: String, claudeSession: Any?, intoTabsReferencing contentId: String) -> Bool {
    var allInjected = true
    for url in tabURLsByContentId[contentId] ?? [] {
        guard var object = tabObjects[url], object["workingDirectory"] == nil else { continue }
        object["workingDirectory"] = workingDirectory
        if let claudeSession {
            object["claudeSession"] = claudeSession
        }
        guard let data = jsonData(of: object) else {
            report("could not re-encode tab snapshot \(url.lastPathComponent)")
            allInjected = false
            continue
        }
        guard writeVerified(data, to: url) else {
            allInjected = false
            continue
        }
        tabObjects[url] = object
        injectedTabs += 1
    }
    return allInjected
}

for directory in childDirectories(of: contentDirectory) {
    for url in childURLs(of: directory) where url.pathExtension == "json" {
        guard let contentId = snapshotIdInFileName(of: url) else {
            report("content snapshot \(url.lastPathComponent) has an unreadable name, left alone")
            continue
        }
        guard let object = jsonObject(at: url), let history = object["terminalHistory"] as? String else {
            report("unreadable content snapshot \(url.lastPathComponent), left alone")
            continue
        }
        let historyData = Data(trimmingTrailingBlanks(history).utf8)
        let historyURL = url.deletingPathExtension().appendingPathExtension("txt")

        if fileManager.fileExists(atPath: historyURL.path) {
            guard fileManager.contents(atPath: historyURL.path) == historyData else {
                report("\(historyURL.lastPathComponent) differs from the history in \(url.lastPathComponent), both left alone")
                continue
            }
            if removeFile(at: url) {
                reclaimedConversions += 1
            }
            continue
        }

        let claudeSession = object["claudeSession"]
        let workingDirectory = object["workingDirectory"] as? String ?? ""
        guard inject(workingDirectory: workingDirectory, claudeSession: claudeSession, intoTabsReferencing: contentId) else {
            report("\(url.lastPathComponent) not converted — a tab snapshot referencing it could not be updated")
            continue
        }
        guard writeVerified(historyData, to: historyURL), removeFile(at: url) else { continue }
        convertedContent += 1
    }
}

var tabsWithoutContent = 0
for (url, object) in tabObjects where object["workingDirectory"] == nil {
    var filled = object
    filled["workingDirectory"] = ""
    guard let data = jsonData(of: filled), writeVerified(data, to: url) else {
        report("could not fill in the working directory of \(url.lastPathComponent)")
        continue
    }
    tabObjects[url] = filled
    tabsWithoutContent += 1
    note("\(url.lastPathComponent) references no readable content snapshot, working directory left empty")
}

print("")
print("tab snapshots given their metadata: \(injectedTabs)")
print("content snapshots converted to .txt: \(convertedContent)")
print("leftover .json deleted next to an identical .txt: \(reclaimedConversions)")
print("tab snapshots with no content to take metadata from: \(tabsWithoutContent)")
print("problems: \(problems)")

if !options.apply {
    print("")
    print("nothing was written — rerun with --apply")
}

print("")
print("Do not run a build older than the .txt change afterwards: its removeEmptyTabDirectories")
print("counts only .json, reads every content directory as empty, and deletes the .txt with it.")

exit(problems == 0 ? 0 : 1)
