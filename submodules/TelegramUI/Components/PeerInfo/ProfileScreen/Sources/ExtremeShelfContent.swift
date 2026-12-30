import ComponentFlow
import PeerInfoCommon
import UIKit

final class ExtremeShelfContent: ProfileInfoRowCustomContent {
    private let shelf = ExtremeProfileShelf(frame: .zero)
    private var profile = ExtremeLocalProfile()

    func decorate(_ rows: [ProfileInfoCardView.Row], account: Int64) -> [ProfileInfoCardView.Row] {
        let local = ExtremeLocalProfile.load(account)
        guard local.visible else { return rows }
        self.profile = local
        let result = rows.filter { row in
            if row.id == "username" && !local.handles.isEmpty { return false }
            if row.id == "phone" && !local.numbers.isEmpty { return false }
            return true
        }
        let shelfRow = ProfileInfoCardView.Row(
            id: "extreme.local.shelf", label: "", value: NSAttributedString(string: ""),
            accessibilityLabel: "EXTREME", custom: self
        )
        return [shelfRow] + result
    }

    override var accessibilityValue: String? { self.shelf.accessibilityLabel }

    override func measure(width: CGFloat, transition: ComponentTransition) -> CGFloat {
        if self.shelf.superview == nil { self.view.addSubview(self.shelf) }
        let available = max(1, width - 20)
        let height = self.shelf.measure(self.profile, width: available)
        self.shelf.frame = CGRect(x: 10, y: 10, width: available, height: height)
        return height + 20
    }
}
