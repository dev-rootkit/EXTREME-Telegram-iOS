import ComponentFlow
import AccountContext
import TelegramPresentationData
import PeerInfoCommon
import UIKit

final class ExtremeShelfContent: ProfileInfoRowCustomContent {
    private let shelf = ExtremeGiftShelf(frame: .zero)
    private var profile = ExtremeLocalProfile()

    private var context: AccountContext?
    private var fields: [ExtremeLocalProfile.DisplayRow] = []

    func open(_ id: String, from view: UIView) {
        fields.first { $0.id == id }?.present(from: view)
    }

    func decorate(_ rows: [ProfileInfoCardView.Row], context: AccountContext, strings: PresentationStrings) -> [ProfileInfoCardView.Row] {
        self.context = context
        self.fields = []
        let account = context.account.peerId.id._internalGetInt64Value()
        let local = ExtremeLocalProfile.load(account)
        guard local.visible else { return rows }
        self.profile = local
        let result = rows.filter { row in
            if row.id == "username" && !local.handles.isEmpty { return false }
            if row.id == "phone" && !local.numbers.isEmpty { return false }
            return true
        }
        self.fields = local.displayRows(strings: strings, includeGram: true)
        let attributes = ProfileInfoCardView.valueAttributes(color: ProfileInfoCardView.Colors.textSentinels.accentAction)
        let additional = self.fields.map { field in
            ProfileInfoCardView.Row(
                id: field.id, label: field.label, rightLabel: "EXTREME",
                value: NSAttributedString(string: field.value, attributes: attributes),
                hasTap: true, accessibilityLabel: field.label + ", " + field.value
            )
        }
        guard local.hasShelf else { return additional + result }
        let shelfRow = ProfileInfoCardView.Row(
            id: "extreme.local.shelf", label: "", value: NSAttributedString(string: ""),
            accessibilityLabel: "EXTREME", custom: self
        )
        return additional + [shelfRow] + result
    }

    override var accessibilityValue: String? { self.shelf.accessibilityLabel }

    override func measure(width: CGFloat, transition: ComponentTransition) -> CGFloat {
        if self.shelf.superview == nil { self.view.addSubview(self.shelf) }
        let available = max(1, width - 20)
        guard let context else { return 0 }
        let height = self.shelf.measure(self.profile, context: context, width: available)
        self.shelf.frame = CGRect(x: 10, y: 10, width: available, height: height)
        return height + 20
    }
}
