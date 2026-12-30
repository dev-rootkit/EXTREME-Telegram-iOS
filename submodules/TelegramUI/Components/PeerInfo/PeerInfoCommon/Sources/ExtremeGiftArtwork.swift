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

/// Small visual-only collection in My Profile. Never joins ProfileGiftsContext's server list.
public final class ExtremeGiftShelf: UIView {
    private var cells: [ExtremeGiftView] = []
    private var controls: [UIButton] = []
    private var identifiers: [String] = []
    private let title = UIButton(type: .system)
    private let legacy = ExtremeProfileShelf(frame: .zero)
    private weak var context: AccountContext?
    public override init(frame: CGRect) {
        super.init(frame: frame)
        title.contentHorizontalAlignment = .leading
        title.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        title.titleLabel?.adjustsFontSizeToFitWidth = true
        title.addTarget(self, action: #selector(open), for: .touchUpInside)
        addSubview(title)
        addSubview(legacy)
    }
    public required init?(coder: NSCoder) { return nil }

    public func measure(_ profile: ExtremeLocalProfile, context: AccountContext, width: CGFloat) -> CGFloat {
        self.context = context
        let samples = profile.ordered.prefix(6)
        legacy.isHidden = !samples.isEmpty || profile.gifts.isEmpty
        title.isHidden = !legacy.isHidden
        identifiers = samples.map { "extreme:" + $0.id.uuidString }
        accessibilityLabel = "Подарки, \(profile.items.count)"
        while cells.count > samples.count {
            cells.removeLast().removeFromSuperview()
            controls.removeLast().removeFromSuperview()
        }
        if !legacy.isHidden {
            var old = profile
            old.handles = []
            old.numbers = []
            let height = legacy.measure(old, width: width)
            legacy.frame = CGRect(x: 0, y: 0, width: width, height: height)
            return height
        }
        title.setTitle("Подарки · \(profile.items.count)  ›    EXTREME", for: .normal)
        title.frame = CGRect(x: 4, y: 0, width: max(1, width - 8), height: 40)
        let side = max(1, floor((width - 12) / 3))
        for (index, item) in samples.enumerated() {
            if index >= cells.count {
                let cell = ExtremeGiftView(frame: .zero)
                addSubview(cell)
                cells.append(cell)
                let button = UIButton(type: .custom)
                button.tag = index
                button.addTarget(self, action: #selector(openTile(_:)), for: .touchUpInside)
                addSubview(button)
                controls.append(button)
            }
            let cell = cells[index]
            cell.frame = CGRect(x: CGFloat(index % 3) * (side + 6), y: 40 + CGFloat(index / 3) * (side + 6), width: side, height: side)
            cell.configure(context: context, art: item.design, number: item.number, pinned: item.pinned)
            cell.accessibilityElementsHidden = true
            controls[index].frame = cell.frame
            controls[index].accessibilityLabel = "\(item.title) #\(item.number)"
        }
        return 40 + CGFloat((samples.count + 2) / 3) * (side + 6)
    }

    @objc private func openTile(_ sender: UIButton) {
        guard let context, identifiers.indices.contains(sender.tag) else { return }
        ExtremeLocalProfile.showPin(identifiers[sender.tag], context: context, from: self)
    }

    /// The v2 host forwards its own gesture recognizer here, in shelf coordinates.
    public func control(at point: CGPoint) -> (() -> Void)? {
        if !title.isHidden && title.frame.contains(point) {
            return { [weak self] in self?.open() }
        }
        guard let tile = controls.first(where: { $0.frame.contains(point) }) else { return nil }
        return { [weak self, weak tile] in
            if let tile { self?.openTile(tile) }
        }
    }

    @objc public func open() {
        guard let context, var host = window?.rootViewController else { return }
        while let presented = host.presentedViewController { host = presented }
        guard !host.isBeingDismissed else { return }
        let gallery = ExtremeGiftGallery(context: context, readOnly: true)
        let nav = UINavigationController(rootViewController: gallery)
        nav.modalPresentationStyle = .pageSheet
        host.present(nav, animated: true)
    }
}

extension ExtremeLocalProfile {
    public struct Pin {
        public let id: String
        public let title: String
        public let number: Int32
        public let attributes: [StarGift.UniqueGift.Attribute]
    }

    public var pins: [Pin] {
        guard enabled else { return [] }
        return items.filter { $0.pinned }.prefix(Self.maxPins).compactMap { item -> Pin? in
            guard let design = item.design else { return nil }
            return Pin(id: "extreme:" + item.id.uuidString, title: item.title, number: item.number, attributes: design.attributes)
        }
    }

    public static func showPin(_ id: String, context: AccountContext, from view: UIView) {
        let profile = Self.load(context.account.peerId.id._internalGetInt64Value())
        guard profile.enabled, let item = profile.items.first(where: { "extreme:" + $0.id.uuidString == id }),
              let draft = ExtremeGiftDraft(item: item), var host = view.window?.rootViewController else { return }
        while let next = host.presentedViewController { host = next }
        let controller = ExtremeGiftDesigner(context: context, draft: draft, readOnly: true)
        let nav = UINavigationController(rootViewController: controller)
        controller.navigationItem.rightBarButtonItem = UIBarButtonItem(systemItem: .close, primaryAction: UIAction { [weak nav] _ in
            nav?.dismiss(animated: true)
        })
        nav.modalPresentationStyle = .pageSheet
        nav.sheetPresentationController?.prefersGrabberVisible = true
        host.present(nav, animated: true)
    }
}
