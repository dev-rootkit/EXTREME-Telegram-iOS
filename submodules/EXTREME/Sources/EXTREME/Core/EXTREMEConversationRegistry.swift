import Foundation

/// Result of preparing a Telegram message for display.
/// Protected messages never fall back to their ciphertext or plaintext when decryption fails.
public enum EXTREMEDisplayTextResult: Equatable {
    case plain(String)
    case decrypted(String)
    case unavailable
}

/// Process-local registry of verified conversations used by Telegram's message renderers.
/// The registry stores opaque conversation handles only; key material remains in Keychain.
public final class EXTREMEConversationRegistry {
    private struct ChatKey: Hashable {
        let accountID: Int64
        let peerNamespace: EXTREMEPeerNamespace
        let peerID: Int64
    }

    private struct Entry {
        let client: EXTREMEClient
        let conversation: EXTREMEConversation
    }

    public static let shared = EXTREMEConversationRegistry()

    private let lock = NSLock()
    private var entries: [ChatKey: Entry] = [:]

    private init() {}

    /// Registers a locally verified conversation for message display in this process.
    public func register(
        client: EXTREMEClient,
        conversation: EXTREMEConversation,
        accountID: Int64,
        peerNamespace: EXTREMEPeerNamespace,
        peerID: Int64
    ) throws {
        guard accountID > 0, peerID != 0,
              conversation.matches(accountID: accountID, peerNamespace: peerNamespace, peerID: peerID) else {
            throw EXTREMEClientError.invalidIdentity
        }
        let key = ChatKey(
            accountID: accountID,
            peerNamespace: peerNamespace,
            peerID: peerID
        )
        self.lock.lock()
        self.entries[key] = Entry(client: client, conversation: conversation)
        self.lock.unlock()
    }

    /// Removes the process-local display session for a chat.
    public func remove(
        accountID: Int64,
        peerNamespace: EXTREMEPeerNamespace,
        peerID: Int64
    ) {
        let key = ChatKey(
            accountID: accountID,
            peerNamespace: peerNamespace,
            peerID: peerID
        )
        self.lock.lock()
        self.entries.removeValue(forKey: key)
        self.lock.unlock()
    }

    /// Peer envelopes require a registered verified session. Device tests are
    /// resolved separately, without reading or registering peer sessions.
    public func resolve(
        _ text: String,
        accountID: Int64,
        peerNamespace: EXTREMEPeerNamespace,
        peerID: Int64
    ) -> EXTREMEDisplayTextResult {
        guard EXTREMEClient.isProtectedText(text) else {
            return .plain(text)
        }
        guard text.utf8.count <= 4096,
              accountID > 0,
              peerID != 0 else {
            return .unavailable
        }
        if EXTREMEClient.isCustomEncodedText(text) {
            do {
                return .decrypted(try EXTREMEClient.decodeCustomText(text))
            } catch {
                return .unavailable
            }
        }
        if text.hasPrefix(EXTREMEDeviceTest.prefix) {
            guard peerNamespace == .user,
                  let value = EXTREMEDeviceTest.read(text, accountID: accountID, peerID: peerID) else { return .unavailable }
            return .decrypted(value)
        }
        if text.hasPrefix(EXTREMESavedTest.prefix) {
            guard peerNamespace == .user, accountID == peerID,
                  let value = EXTREMESavedTest.read(text, accountID: accountID) else { return .unavailable }
            return .decrypted(value)
        }
        guard text.hasPrefix("EXTREME1:") else {
            return .unavailable
        }

        let key = ChatKey(
            accountID: accountID,
            peerNamespace: peerNamespace,
            peerID: peerID
        )
        self.lock.lock()
        let entry = self.entries[key]
        self.lock.unlock()

        guard let entry else {
            return .unavailable
        }
        do {
            return .decrypted(try entry.client.unprotectText(text, in: entry.conversation))
        } catch {
            return .unavailable
        }
    }
}
