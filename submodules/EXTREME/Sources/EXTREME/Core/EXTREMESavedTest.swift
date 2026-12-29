import CryptoKit
import Foundation

/// Device-local round trip through Saved Messages. Never used for peer pairing.
public enum EXTREMESavedTest {
    public static let prefix = "EXTREME1:SELF1:"

    private static func store(_ accountID: Int64) -> PairingIntegrityKeyStore {
        PairingIntegrityKeyStore(service: "com.devrootkit.extreme.saved-test.v1.\(accountID)")
    }

    private static func context(_ accountID: Int64) -> Data {
        Data("\(prefix)\(accountID)".utf8)
    }

    public static func seal(_ text: String, accountID: Int64) throws -> String {
        guard accountID > 0, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              text.utf8.count <= 1024 else { throw EXTREMEClientError.messageRejected }
        let key = try store(accountID).loadOrCreateKey()
        let box = try AES.GCM.seal(Data(text.utf8), using: key, authenticating: context(accountID))
        guard let bytes = box.combined else { throw EXTREMEClientError.messageRejected }
        return prefix + bytes.base64EncodedString()
    }

    static func read(_ wire: String, accountID: Int64) -> String? {
        guard accountID > 0, wire.hasPrefix(prefix), wire.utf8.count <= 4096,
              let data = Data(base64Encoded: String(wire.dropFirst(prefix.count))),
              let box = try? AES.GCM.SealedBox(combined: data),
              let key = try? store(accountID).loadOrCreateKey(createIfMissing: false),
              let bytes = try? AES.GCM.open(box, using: key, authenticating: context(accountID)) else { return nil }
        return String(data: bytes, encoding: .utf8)
    }
}
