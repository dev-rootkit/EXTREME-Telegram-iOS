import UIKit
import AccountContext
import TelegramPresentationData
import TelegramCore
import TextFormat
import TelegramStringFormatting
import PeerInfoCommon

final class LocalProfileFields {
    private var fields: [ExtremeLocalProfile.DisplayRow] = []
    private(set) var usernameId: String?

    func field(id: String) -> ExtremeLocalProfile.DisplayRow? {
        return fields.first { $0.id == id }
    }

    func field(mention: String) -> ExtremeLocalProfile.DisplayRow? {
        return fields.first { $0.value == mention }
    }

    func decorate(_ rows: [ProfileInfoCardView.Row], context: AccountContext, strings: PresentationStrings) -> [ProfileInfoCardView.Row] {
        let local = ExtremeLocalProfile.load(context.account.peerId.id._internalGetInt64Value())
        fields = local.displayRows(strings: strings)
        usernameId = nil
        guard !fields.isEmpty else { return rows }

        let colors = ProfileInfoCardView.Colors.textSentinels
        let attributes = ProfileInfoCardView.valueAttributes(color: colors.accentAction)
        let phones = fields.filter { $0.value.hasPrefix("+") }
        let names = fields.filter { $0.value.hasPrefix("@") }
        var result = rows.filter { row in
            !(row.id == "phone" && !phones.isEmpty || row.id == "username" && !names.isEmpty)
        }
        if let first = names.first {
            usernameId = first.id
            let rest = names.dropFirst().map { $0.value }.joined(separator: ", ")
            let extra = rest.isEmpty ? nil : strings.Profile_AdditionalUsernames(rest).string
            let extraText = extra.map { text in
                ProfileScreenComponent.entityText(text, entities: generateTextEntities(text, enabledTypes: [.mention]),
                    color: colors.value, linkColor: colors.accentAction, fontSize: 15.0, underlineLinks: false)
            }
            let row = ProfileInfoCardView.Row(
                id: first.id, label: first.label, value: NSAttributedString(string: first.value, attributes: attributes),
                extra: extraText, icon: .qrCode, hasTap: true,
                accessibilityLabel: first.label + ", " + first.value + (extra.map { ", " + $0 } ?? ""),
                iconAccessibilityLabel: strings.InviteLink_QRCode_Share
            )
            let insertion = result.firstIndex { $0.id == "phone" }.map { $0 + 1 } ?? 0
            result.insert(row, at: insertion)
        }
        let numberRows = phones.map { field in
            ProfileInfoCardView.Row(id: field.id, label: field.label,
                value: NSAttributedString(string: field.value, attributes: attributes),
                hasTap: true, accessibilityLabel: field.label + ", " + field.value)
        }
        return numberRows + result
    }
}
