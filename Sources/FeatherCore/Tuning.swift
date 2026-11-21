import Foundation

public enum Tuning {
    public static let scrollbackLines = 2000

    public static let commandPollInterval: TimeInterval = 10
    public static let commandNotifyThreshold: TimeInterval = 5
    public static let idleQuietPeriod: TimeInterval = 15
    public static let attentionDebounce: TimeInterval = 2
    public static let startupQuietPeriod: TimeInterval = 2

    public static let snapshotInterval: TimeInterval = 3600
    public static let snapshotRetention: TimeInterval = 30 * 24 * 3600
    public static let windowSnapshotPageSize = 10

    public static var snapshotRoot: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("feather_sessions")
    }
}
