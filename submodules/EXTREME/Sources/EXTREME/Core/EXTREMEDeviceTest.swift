import Foundation

/// Device-only test messages use the regular cipher and codec, but never a peer's pairing key.
public enum EXTREMEDeviceTest {
    public static let prefix = "EXTREME1:TEST1:"

    private static func keyStore(_ accountID: Int64) -> PairingIntegrityKeyStore {
        PairingIntegrityKeyStore(service: "com.devrootkit.extreme.device-test.v1.\(accountID)")
    }

    private static func context(_ accountID: Int64, _ peerID: Int64) -> Data {
        Data("\(prefix)\(accountID):\(peerID)".utf8)
    }

    /// The caller must explicitly select test delivery. This is never a fallback for a failed send.
    public static func seal(_ text: String, accountID: Int64, peerID: Int64, mode: EXTREMEProtectedMode, algorithm: EXTREMEEncryptionAlgorithm) throws -> String {
        guard accountID > 0, peerID > 0, text.utf8.count <= 1024,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw EXTREMEClientError.messageRejected
        }
        let content: String
        switch mode {
        case .encrypted:
            content = text
        case .encryptedAndCustomEncoded:
            content = try EncodingEngine.encode(text)
        }
        let header = mode == .encrypted ? "E:" : "E+CE:"
        let key = try keyStore(accountID).loadOrCreateKey()
        let box = try EncryptionEngine.encrypt(
            Data(content.utf8), using: key, algorithm: algorithm.internalValue,
            keyID: "device-test-" + header, context: context(accountID, peerID)
        )
        let wire = prefix + header + (try MessageEnvelopeCodec.encode(box)).base64EncodedString()
        guard wire.utf8.count <= 4096 else { throw EXTREMEClientError.messageRejected }
        return wire
    }

    /// Reading history never creates a key, opens a session or turns test sending on.
    static func read(_ wire: String, accountID: Int64, peerID: Int64) -> String? {
        guard accountID > 0, peerID > 0, wire.utf8.count <= 4096, wire.hasPrefix(prefix) else { return nil }
        let body = wire.dropFirst(prefix.count)
        let header = body.hasPrefix("E+CE:") ? "E+CE:" : "E:"
        guard body.hasPrefix(header) else { return nil }
        let encoded = String(body.dropFirst(header.count))
        guard let data = Data(base64Encoded: encoded), data.base64EncodedString() == encoded,
              let box = try? MessageEnvelopeCodec.decode(data),
              let key = try? keyStore(accountID).loadOrCreateKey(createIfMissing: false),
              let bytes = try? EncryptionEngine.decrypt(
                box, using: key, expectedKeyID: "device-test-" + header, context: context(accountID, peerID)
              ), let value = String(data: bytes, encoding: .utf8) else { return nil }
        if header == "E+CE:" { return try? EncodingEngine.decode(value) }
        return value
    }
}
