import Foundation

public enum FixtureComparison {
    public static func differencesAgainstFixture(of app: WorkspaceUnderTest, scenario: String) -> [String] {
        let fixtureDirectory = WorkspaceUnderTest.fixturesDirectory.appendingPathComponent(scenario)
        if ProcessInfo.processInfo.environment["FEATHER_UPDATE_FIXTURES"] == "1" {
            try? FileManager.default.removeItem(at: fixtureDirectory)
            try? FileManager.default.createDirectory(
                at: fixtureDirectory.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try? FileManager.default.copyItem(at: app.snapshotRootDirectory, to: fixtureDirectory)
            return []
        }

        let producedPaths = app.snapshotFilePaths()
        let expectedPaths = filePaths(under: fixtureDirectory)
        guard producedPaths == expectedPaths else {
            return ["produced \(producedPaths) but the fixture holds \(expectedPaths)"]
        }
        return producedPaths.compactMap { path in
            let produced = FileManager.default.contents(
                atPath: app.snapshotRootDirectory.appendingPathComponent(path).path
            )
            let expected = FileManager.default.contents(
                atPath: fixtureDirectory.appendingPathComponent(path).path
            )
            return produced == expected ? nil : "\(path) does not match the fixture"
        }
    }

    private static func filePaths(under directory: URL) -> [String] {
        let urls = regularFileURLs(under: directory)
        let prefix = directory.standardizedFileURL.path + "/"
        return urls.map { $0.standardizedFileURL.path.replacingOccurrences(of: prefix, with: "") }.sorted()
    }

    public static func regularFileURLs(under directory: URL) -> [URL] {
        let enumerator = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )
        return (enumerator?.allObjects as? [URL] ?? []).filter { url in
            (try? url.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true
        }
    }
}
