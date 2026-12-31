import UIKit
import AccountContext
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData

// A local accessory in the chat's reserved bottom inset. No Message or wallet object.
public final class ExtremeDemoCards: UIView {
    public var onClose: (() -> Void)?
    public var onView: ((ExtremeLocalProfile.DemoCard) -> Void)?
    private weak var context: AccountContext?
    private var cards: [ExtremeLocalProfile.DemoCard] = []
    private var index = 0
    private var own = false
    private let background = CAGradientLayer()
    private let art = ExtremeGiftView()
    private let diamond = UIImageView(image: UIImage(systemName: "diamond.fill"))
    private let badge = UILabel()
    private let titleLabel = UILabel()
    private let subtitle = UILabel()
    private let properties = [UILabel(), UILabel(), UILabel()]
    private let previous = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let close = UIButton(type: .system)
    private let action = UIButton(type: .system)

    public override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        layer.cornerRadius = 24
        layer.cornerCurve = .continuous
        layer.addSublayer(background)
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.13).cgColor
        addSubview(art)
        diamond.contentMode = .scaleAspectFit
        diamond.tintColor = .white
        addSubview(diamond)
        for label in [badge, titleLabel, subtitle] + properties {
            label.textAlignment = .center
            label.textColor = .white
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.75
            addSubview(label)
        }
        badge.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        subtitle.font = .systemFont(ofSize: 14)
        subtitle.textColor = .white.withAlphaComponent(0.8)
        for button in [previous, nextButton, close, action] {
            button.tintColor = .white
            addSubview(button)
        }
        close.setImage(UIImage(systemName: "xmark"), for: .normal)
        close.accessibilityLabel = "Свернуть карточки"
        close.addTarget(self, action: #selector(collapse), for: .touchUpInside)
        previous.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        previous.accessibilityLabel = "Новее"
        nextButton.setImage(UIImage(systemName: "chevron.right"), for: .normal)
        nextButton.accessibilityLabel = "Старее"
        previous.addTarget(self, action: #selector(newer), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(older), for: .touchUpInside)
        action.layer.cornerRadius = 18
        action.backgroundColor = .white.withAlphaComponent(0.14)
        action.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        action.addTarget(self, action: #selector(show), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { return nil }

    public func bind(context: AccountContext, cards: [ExtremeLocalProfile.DemoCard], own: Bool) {
        guard cards != self.cards || self.context !== context || self.own != own else { return }
        self.context = context
        self.cards = cards
        self.own = own
        index = 0
        render()
    }

    @objc private func collapse() { onClose?() }
    @objc private func newer() { if index > 0 { index -= 1; render() } }
    @objc private func older() { if index + 1 < cards.count { index += 1; render() } }
    @objc private func show() {
        guard cards.indices.contains(index) else { return }
        if cards[index].gift != nil { onView?(cards[index]) } else { collapse() }
    }

    private func render() {
        guard let context, cards.indices.contains(index) else { return }
        let card = cards[index]
        let stamp = DateFormatter.localizedString(from: Date(timeIntervalSince1970: TimeInterval(card.date)), dateStyle: .short, timeStyle: .short)
        let page = cards.count > 1 ? "  \(index + 1)/\(cards.count)" : ""
        badge.text = (own ? "Демо · Только здесь" : "Демо · Без отправки") + page
        previous.isHidden = index == 0
        nextButton.isHidden = index + 1 == cards.count
        diamond.isHidden = card.gift != nil
        art.isHidden = card.gift == nil
        var rows: [(String, String)] = []
        if let gift = card.gift {
            let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
            let design = gift.design
            art.configure(context: context, art: design)
            background.colors = [UIColor(white: 0.29, alpha: 0.97).cgColor, UIColor(white: 0.13, alpha: 0.98).cgColor]
            if let backdrop = design?.backdrop, case let .backdrop(_, _, inner, outer, _, _, _) = backdrop {
                func shade(_ color: Int32, _ scale: CGFloat) -> CGColor {
                    let rgb = UInt32(bitPattern: color)
                    return UIColor(red: CGFloat((rgb >> 16) & 255) * scale, green: CGFloat((rgb >> 8) & 255) * scale, blue: CGFloat(rgb & 255) * scale, alpha: 0.98).cgColor
                }
                background.colors = [shade(inner, 0.56 / 255), shade(outer, 0.34 / 255)]
            }
            titleLabel.text = own ? strings.Notification_StarGift_Purchased_Title : strings.Notification_StarGift_TitleShort
            subtitle.text = gift.title + (gift.regularPrice == nil ? " #\(gift.number)" : "")
            if let price = gift.regularPrice {
                rows = [("Цена", "\(price) ⭐️"), ("Дата", stamp)]
            } else if let design {
                rows.append((strings.Notification_StarGift_Model, design.model.extremeName))
                if let backdrop = design.backdrop { rows.append((strings.Notification_StarGift_Backdrop, backdrop.extremeName)) }
                if let pattern = design.pattern { rows.append((strings.Notification_StarGift_Symbol, pattern.extremeName)) }
            }
            action.setTitle(strings.Notification_StarGift_View, for: .normal)
        } else {
            art.configure(context: context, art: nil)
            background.colors = [UIColor.systemBlue.cgColor, UIColor(red: 0.06, green: 0.18, blue: 0.42, alpha: 1).cgColor]
            titleLabel.text = (card.grams ?? "") + " GRAM"
            subtitle.text = stamp
            rows = [("Только на этом устройстве", ""), ("Средства не переводились", "")]
            action.setTitle("OK", for: .normal)
        }
        for (i, label) in properties.enumerated() {
            label.attributedText = nil
            guard i < rows.count else { continue }
            let pair = rows[i]
            let text = NSMutableAttributedString(string: pair.0 + "  ", attributes: [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: UIColor.white.withAlphaComponent(0.72)])
            text.append(NSAttributedString(string: pair.1, attributes: [.font: UIFont.systemFont(ofSize: 13, weight: .medium), .foregroundColor: UIColor.white]))
            label.attributedText = text
        }
        setNeedsLayout()
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        background.frame = bounds
        let w = bounds.width
        let h = bounds.height
        let side = max(0, h - 194)
        badge.frame = CGRect(x: 24, y: 7, width: w - 62, height: 22)
        close.frame = CGRect(x: w - 40, y: 0, width: 40, height: 40)
        art.frame = CGRect(x: (w - side) / 2, y: 32, width: side, height: side)
        diamond.frame = art.frame.insetBy(dx: 14, dy: 14)
        previous.frame = CGRect(x: 0, y: 34, width: 46, height: side)
        nextButton.frame = CGRect(x: w - 46, y: 34, width: 46, height: side)
        titleLabel.frame = CGRect(x: 10, y: h - 157, width: w - 20, height: 22)
        subtitle.frame = CGRect(x: 10, y: h - 135, width: w - 20, height: 19)
        for (i, label) in properties.enumerated() {
            label.frame = CGRect(x: 10, y: h - 110 + CGFloat(i * 19), width: w - 20, height: 19)
        }
        action.frame = CGRect(x: (w - 120) / 2, y: h - 47, width: 120, height: 36)
    }
}
