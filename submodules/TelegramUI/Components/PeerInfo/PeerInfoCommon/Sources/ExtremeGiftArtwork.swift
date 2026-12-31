import UIKit
import SwiftSignalKit
import AccountContext
import TelegramCore
import TelegramPresentationData
import ComponentFlow
import ComponentDisplayAdapters
import GiftItemComponent

typealias ExtremeAttribute = StarGift.UniqueGift.Attribute

extension ExtremeAttribute {
    var extremeName: String {
        switch self {
        case let .model(name, _, _, _), let .pattern(name, _, _), let .backdrop(name, _, _, _, _, _, _): return name
        case .originalInfo: return ""
        }
    }
}

struct ExtremeArtwork: Equatable {
    var model: ExtremeAttribute
    var pattern: ExtremeAttribute?
    var backdrop: ExtremeAttribute?

    var attributes: [ExtremeAttribute] { [model, pattern, backdrop].compactMap { $0 } }

    init?(attributes: [ExtremeAttribute]) {
        guard let model = attributes.first(where: { $0.attributeType == .model }) else { return nil }
        self.model = model
        self.pattern = attributes.first(where: { $0.attributeType == .pattern })
        self.backdrop = attributes.first(where: { $0.attributeType == .backdrop })
    }

    init(gift: StarGift.Gift) {
        model = .model(name: "Original", file: gift.file, rarity: .permille(0), crafted: false)
    }
}

extension ExtremeLocalProfile.Decoration {
    private final class Cached: NSObject {
        let artwork: ExtremeArtwork
        init(_ value: ExtremeArtwork) { self.artwork = value }
    }
    private static let cache: NSCache<NSData, Cached> = {
        let result = NSCache<NSData, Cached>()
        result.countLimit = 72
        return result
    }()

    var design: ExtremeArtwork? {
        let key = artwork as NSData
        if let value = Self.cache.object(forKey: key) { return value.artwork }
        guard let decoded = try? JSONDecoder().decode([ExtremeAttribute].self, from: artwork),
              let result = ExtremeArtwork(attributes: decoded) else { return nil }
        Self.cache.setObject(Cached(result), forKey: key)
        return result
    }
}

/// Uses Telegram's native gift renderer without passing a purchasable gift or an action.
final class ExtremeGiftView: UIView {
    private var renderer = ComponentView<Empty>()
    private var current: ExtremeArtwork?
    private weak var context: AccountContext?
    private var number: Int32?
    private var pinned = false
    private var selected = false

    func configure(context: AccountContext, art: ExtremeArtwork?, number: Int32? = nil, pinned: Bool = false, selected: Bool = false, animated: Bool = false) {
        if current != art && !animated {
            renderer.view?.removeFromSuperview()
            renderer = ComponentView()
        }
        self.context = context
        self.current = art
        self.number = number
        self.pinned = pinned
        self.selected = selected
        isUserInteractionEnabled = false
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let context, let current, bounds.width > 0 else { return }
        let pd = context.sharedContext.currentPresentationData.with { $0 }
        let motion = !UIAccessibility.isReduceMotionEnabled && !ProcessInfo.processInfo.isLowPowerModeEnabled
        let component = GiftItemComponent(
            context: context, theme: pd.theme, strings: pd.strings,
            subject: .preview(attributes: current.attributes, rarity: nil),
            badge: number.map { "#\($0)" }, isSelected: selected, isPinned: pinned,
            animateChanges: motion, mode: .grid, allowAnimations: motion
        )
        let size = renderer.update(transition: .immediate, component: AnyComponent(component), environment: {}, containerSize: bounds.size)
        if let view = renderer.view {
            if view.superview == nil { addSubview(view) }
            view.frame = CGRect(origin: .zero, size: size)
        }
    }
}

extension ExtremeLocalProfile.Decoration {
    public var displayAttributes: [StarGift.UniqueGift.Attribute]? { design?.attributes }
}

extension ExtremeLocalProfile {
    public var wornFileId: Int64? {
        guard enabled, let wornId, let item = items.first(where: { $0.id == wornId }),
              let design = item.design, case let .model(_, file, _, _) = design.model else { return nil }
        return file.fileId.id
    }

    public struct Pin {
        public let id: String
        public let title: String
        public let number: Int32
        public let attributes: [StarGift.UniqueGift.Attribute]
    }

    public var pins: [Pin] {
        guard enabled else { return [] }
        return ordered.filter { $0.pinned && $0.regularPrice == nil }.prefix(Self.maxPins).compactMap { item -> Pin? in
            guard let design = item.design else { return nil }
            return Pin(id: "extreme:" + item.id.uuidString, title: item.title, number: item.number, attributes: design.attributes)
        }
    }
}
