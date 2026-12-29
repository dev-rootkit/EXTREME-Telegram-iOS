import Foundation

/// Extensions can only use a real App Group. A standalone EXTREME install
/// keeps its own data inside the app sandbox, never in Documents or a cache.
struct ExtremeAppStorage {
    let url: URL
    let isPrivate: Bool

    static func resolve(bundleId: String, groupURL: URL?, supportURL: URL?) throws -> ExtremeAppStorage {
        if bundleId == "com.devrootkit.extreme", let supportURL {
            let local = supportURL.appendingPathComponent("EXTREME", isDirectory: true)
            // Preserve a standalone installation across changes to the signing profile.
            if groupURL == nil || FileManager.default.fileExists(atPath: local.path) {
                try FileManager.default.createDirectory(at: local, withIntermediateDirectories: true)
                return ExtremeAppStorage(url: local, isPrivate: true)
            }
        }
        guard let groupURL else {
            throw CocoaError(.fileNoSuchFile)
        }
        return ExtremeAppStorage(url: groupURL, isPrivate: false)
    }
}
