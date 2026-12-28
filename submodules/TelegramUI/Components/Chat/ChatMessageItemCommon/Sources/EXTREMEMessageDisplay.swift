import Foundation
import TelegramCore
import EXTREME

/// Resolves an EXTREME transport envelope for a specific local Telegram chat.
/// Plain Telegram text is returned unchanged. Protected text is never shown as
/// plaintext or raw envelope when the verified conversation is unavailable.
public func resolveEXTREMEMessageText(
    _ text: String,
    accountPeerId: EnginePeer.Id,
    chatPeerId: EnginePeer.Id
) -> EXTREMEDisplayTextResult {
    guard EXTREMEClient.isProtectedText(text) else {
        return .plain(text)
    }

    let namespace: EXTREMEPeerNamespace
    switch chatPeerId.namespace {
    case Namespaces.Peer.CloudUser:
        namespace = .user
    case Namespaces.Peer.CloudGroup:
        namespace = .legacyGroup
    case Namespaces.Peer.CloudChannel:
        namespace = .channel
    default:
        return .unavailable
    }

    return EXTREMEConversationRegistry.shared.resolve(
        text,
        accountID: accountPeerId.id._internalGetInt64Value(),
        peerNamespace: namespace,
        peerID: chatPeerId.id._internalGetInt64Value()
    )
}
