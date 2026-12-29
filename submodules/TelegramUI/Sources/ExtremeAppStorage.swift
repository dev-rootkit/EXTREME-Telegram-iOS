import Foundation

/// Extensions can only use a real App Group. A standalone EXTREME install
/// keeps its own data inside the app sandbox, never in Documents or a cache.
struct ExtremeAppStorage {
    let url: URL
    let isPrivate: Bool

    enum StorageError: Error {
        case sharedContainerUnavailable
    }

    static func resolve(bundleId: String, groupURL: URL?, supportURL: URL?) throws -> ExtremeAppStorage {
        guard bundleId == "com.devrootkit.extreme" else {
            guard let groupURL else { throw CocoaError(.fileNoSuchFile) }
            return ExtremeAppStorage(url: groupURL, isPrivate: false)
        }
        guard let supportURL else { throw CocoaError(.fileNoSuchFile) }
        let files = FileManager.default
        try files.createDirectory(at: supportURL, withIntermediateDirectories: true)
        // Listing must succeed. An inaccessible directory is not a fresh install.
        let entries = try files.contentsOfDirectory(atPath: supportURL.path)
        let local = supportURL.appendingPathComponent("EXTREME", isDirectory: true)
        let sharedMarker = supportURL.appendingPathComponent("EXTREME.shared")
        if entries.contains(sharedMarker.lastPathComponent) {
            guard let groupURL else { throw StorageError.sharedContainerUnavailable }
            return ExtremeAppStorage(url: groupURL, isPrivate: false)
        }
        if !entries.contains(local.lastPathComponent), let groupURL {
            // Remember which store owns the account across changes to signing.
            try Data([1]).write(to: sharedMarker, options: .atomic)
            return ExtremeAppStorage(url: groupURL, isPrivate: false)
        }
        try files.createDirectory(at: local, withIntermediateDirectories: true)
        return ExtremeAppStorage(url: local, isPrivate: true)
    }
}
