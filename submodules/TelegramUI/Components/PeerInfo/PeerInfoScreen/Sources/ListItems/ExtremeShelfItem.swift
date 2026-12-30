import AccountContext
import AsyncDisplayKit
import Display
import PeerInfoCommon
import TelegramPresentationData
import UIKit

final class ExtremeShelfItem: PeerInfoScreenItem {
    let id: AnyHashable = "extreme.local.shelf"
    let profile: ExtremeLocalProfile

    init(profile: ExtremeLocalProfile) {
        self.profile = profile
    }

    func node() -> PeerInfoScreenItemNode {
        return ExtremeShelfNode()
    }
}

private final class ExtremeShelfNode: PeerInfoScreenItemNode {
    private let shelf = ExtremeGiftShelf(frame: .zero)

    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: PresentationData, item: PeerInfoScreenItem, topItem: PeerInfoScreenItem?, bottomItem: PeerInfoScreenItem?, hasCorners: Bool, transition: ContainedViewLayoutTransition) -> CGFloat {
        guard let item = item as? ExtremeShelfItem else { return 0 }
        if self.shelf.superview == nil { self.view.addSubview(self.shelf) }
        let available = max(1, width - safeInsets.left - safeInsets.right - 20)
        let height = self.shelf.measure(item.profile, context: context, width: available)
        self.shelf.frame = CGRect(x: safeInsets.left + 10, y: 10, width: available, height: height)
        return height + 20
    }
}
