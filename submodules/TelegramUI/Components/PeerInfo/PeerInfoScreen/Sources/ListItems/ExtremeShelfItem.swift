import Foundation
import AccountContext
import PeerInfoCommon
import TelegramPresentationData
import AsyncDisplayKit
import Display
import TextFormat
import TelegramCore

func localUsernameItem(_ names: [ExtremeLocalProfile.DisplayRow], peer: EnginePeer, strings: PresentationStrings, context: AccountContext, interaction: PeerInfoInteraction) -> PeerInfoScreenLabeledValueItem? {
    guard let first = names.first else { return nil }
    let rest = names.dropFirst().map { $0.value }.joined(separator: ", ")
    let additional = rest.isEmpty ? nil : strings.Profile_AdditionalUsernames(rest).string
    return PeerInfoScreenLabeledValueItem(
        id: first.id, label: strings.Profile_Username, text: first.value, additionalText: additional,
        textColor: .accent, icon: .qrCode,
        action: { _, _ in interaction.getController()?.push(first.screen(context: context, peer: peer)) },
        linkItemAction: { type, item, _, _, _ in
            if case .tap = type, case let .mention(name) = item,
               let field = names.first(where: { $0.value == name }) {
                interaction.getController()?.push(field.screen(context: context, peer: peer))
            }
        },
        iconAction: { interaction.openQrCode() },
        requestLayout: { animated in interaction.requestLayout(animated) }
    )
}
