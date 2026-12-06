import Foundation

public enum SnapshotLocation {
    public static var defaultRoot: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("feather_sessions")
    }

    private static let overrideKey = "FeatherSnapshotRootOverride"

    public static var override: URL? {
        get {
            guard let path = UserDefaults.standard.string(forKey: overrideKey), !path.isEmpty
            else { return nil }
            return URL(fileURLWithPath: path)
        }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue.path, forKey: overrideKey)
            } else {
                UserDefaults.standard.removeObject(forKey: overrideKey)
            }
        }
    }

    public static var root: URL {
        override ?? defaultRoot
    }
}
