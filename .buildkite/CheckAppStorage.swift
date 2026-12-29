import Foundation

@main
struct CheckAppStorage {
    static func main() throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        let group = base.appendingPathComponent("shared")
        let app = "com.devrootkit.extreme"
        let sharedSupport = base.appendingPathComponent("group-install")
        let shared = try ExtremeAppStorage.resolve(bundleId: app, groupURL: group, supportURL: sharedSupport)
        precondition(!shared.isPrivate && shared.url == group)
        do {
            _ = try ExtremeAppStorage.resolve(bundleId: app, groupURL: nil, supportURL: sharedSupport)
            preconditionFailure("Lost App Group must not create an empty account")
        } catch ExtremeAppStorage.StorageError.sharedContainerUnavailable {
            precondition(!FileManager.default.fileExists(atPath: sharedSupport.path + "/EXTREME"))
        }
        let recovered = try ExtremeAppStorage.resolve(bundleId: app, groupURL: group, supportURL: sharedSupport)
        precondition(!recovered.isPrivate && recovered.url == group)
        let standard = try ExtremeAppStorage.resolve(bundleId: "ph.telegra.Telegraph", groupURL: group, supportURL: nil)
        precondition(!standard.isPrivate && standard.url == group)
        let local = try ExtremeAppStorage.resolve(bundleId: app, groupURL: nil, supportURL: base)
        precondition(local.isPrivate && local.url.path == base.path + "/EXTREME")
        let marker = local.url.appendingPathComponent("test")
        try Data([1]).write(to: marker)
        let relaunched = try ExtremeAppStorage.resolve(bundleId: app, groupURL: group, supportURL: base)
        precondition(relaunched.isPrivate && relaunched.url == local.url)
        let data = try Data(contentsOf: marker)
        precondition(data == Data([1]))
        let other = try? ExtremeAppStorage.resolve(bundleId: "ph.telegra.Telegraph", groupURL: nil, supportURL: base)
        precondition(other == nil)
        let blocked = try? ExtremeAppStorage.resolve(bundleId: app, groupURL: nil, supportURL: marker)
        precondition(blocked == nil)
        print("App storage checks passed")
    }
}
