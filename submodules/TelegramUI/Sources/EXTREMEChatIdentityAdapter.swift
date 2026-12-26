import Foundation
import AccountContext
import Postbox
import TelegramCore
import EXTREME

/// Converts Telegram's local account/peer identifiers into EXTREME's stable
/// local identity parameters. Secret chats and non-peer locations are excluded.
struct EXTREMEChatIdentityParameters {
    let accountID: Int64
    let peerNamespace: EXTREMEPeerNamespace
    let peerID: Int64
}

enum EXTREMEChatIdentityAdapter {
    static func make(
        context: AccountContext,
        peerId: PeerId
    ) -> EXTREMEChatIdentityParameters? {
        let namespace: EXTREMEPeerNamespace
        switch peerId.namespace {
        case Namespaces.Peer.CloudUser:
            namespace = .user
        case Namespaces.Peer.CloudGroup:
            namespace = .legacyGroup
        case Namespaces.Peer.CloudChannel:
            namespace = .channel
        default:
            return nil
        }

        // Telegram's self peer ID is globally stable across this user's devices,
        // unlike AccountRecordId, which is a local database record identifier.
        let accountID = context.account.peerId.id._internalGetInt64Value()
        let peerID = peerId.id._internalGetInt64Value()
        guard accountID > 0, peerID != 0 else {
            return nil
        }

        return EXTREMEChatIdentityParameters(
            accountID: accountID,
            peerNamespace: namespace,
            peerID: peerID
        )
    }
}
