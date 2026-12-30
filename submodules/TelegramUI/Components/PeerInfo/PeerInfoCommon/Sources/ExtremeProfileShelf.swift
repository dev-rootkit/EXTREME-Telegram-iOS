import UIKit

extension ExtremeLocalProfile.Gift {
    public var color: UIColor {
        switch self {
        case .crown: return .systemOrange
        case .orbit: return .systemCyan
        case .prism: return .systemPurple
        case .flame: return .systemPink
        case .moon: return .systemIndigo
        case .bolt: return .systemTeal
        }
    }
}

/// Read-only shelf shared by both profile layouts. No URLs, contact actions or gift transfers.
public final class ExtremeProfileShelf: UIView {
    private let backdrop = CAGradientLayer()
    private let heading = UILabel()
    private var lines: [UILabel] = []
    private var tiles: [ExtremeGiftTile] = []
    private var model: ExtremeLocalProfile?

    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.isAccessibilityElement = true
        self.layer.cornerRadius = 19
        self.layer.cornerCurve = .continuous
        self.clipsToBounds = true
        self.backdrop.colors = [UIColor(red: 0.19, green: 0.12, blue: 0.32, alpha: 1).cgColor,
                                UIColor(red: 0.06, green: 0.06, blue: 0.13, alpha: 1).cgColor]
        self.backdrop.startPoint = CGPoint(x: 0, y: 0)
        self.backdrop.endPoint = CGPoint(x: 1, y: 1)
        self.layer.addSublayer(self.backdrop)
        self.heading.font = .systemFont(ofSize: 11, weight: .bold)
        self.heading.textColor = UIColor(red: 0.83, green: 0.71, blue: 1, alpha: 1)
        self.heading.text = "✦   EXTREME    /    ТОЛЬКО У МЕНЯ"
        self.heading.adjustsFontSizeToFitWidth = true
        self.addSubview(self.heading)
    }

    public required init?(coder: NSCoder) { return nil }

    /// Returns the required height. The host owns the outer frame.
    public func measure(_ profile: ExtremeLocalProfile, width: CGFloat) -> CGFloat {
        if self.model != profile {
            self.model = profile
            for view in self.lines { view.removeFromSuperview() }
            for view in self.tiles { view.removeFromSuperview() }
            self.lines = (profile.handles + profile.numbers).map { value in
                let line = UILabel()
                line.text = value
                line.font = .preferredFont(forTextStyle: .headline)
                line.textColor = value.hasPrefix("@") ? UIColor(red: 0.72, green: 0.83, blue: 1, alpha: 1) : .white
                line.numberOfLines = 0
                line.lineBreakMode = .byCharWrapping
                self.addSubview(line)
                return line
            }
            self.tiles = profile.gifts.map { gift in
                let tile = ExtremeGiftTile(gift: gift, edition: profile.edition)
                self.addSubview(tile)
                return tile
            }
            self.accessibilityLabel = (["Локальная витрина"] + profile.handles + profile.numbers + profile.gifts.map { "\($0.name) №\(profile.edition)" }).joined(separator: ", ")
        }
        let available = max(1, width - 28)
        self.heading.frame = CGRect(x: 14, y: 13, width: available, height: 16)
        var y: CGFloat = 35
        for line in self.lines {
            let height = ceil(line.sizeThatFits(CGSize(width: available, height: .greatestFiniteMagnitude)).height)
            line.frame = CGRect(x: 14, y: y, width: available, height: height)
            y += height + 4
        }
        let columns = available >= 257 ? 3 : (available >= 160 ? 2 : 1)
        let tileWidth = floor((available - CGFloat(columns - 1) * 7) / CGFloat(columns))
        if !self.tiles.isEmpty { y += 5 }
        for (index, tile) in self.tiles.enumerated() {
            tile.frame = CGRect(x: 14 + CGFloat(index % columns) * (tileWidth + 7), y: y, width: tileWidth, height: 102)
            if index % columns == columns - 1 || index == self.tiles.count - 1 { y += 109 }
        }
        return y + 9
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.backdrop.frame = self.bounds
        CATransaction.commit()
    }
}

private final class ExtremeGiftTile: UIView {
    private let glow = CAGradientLayer()
    private let picture = UIImageView()
    private let name = UILabel()
    private let serial = UILabel()
    private let sparkle = UIImageView(image: UIImage(systemName: "sparkles"))

    init(gift: ExtremeLocalProfile.Gift, edition: Int) {
        super.init(frame: .zero)
        self.clipsToBounds = true
        self.layer.cornerRadius = 14
        self.layer.cornerCurve = .continuous
        self.layer.borderWidth = 0.5
        self.layer.borderColor = UIColor.white.withAlphaComponent(0.24).cgColor
        self.glow.type = .radial
        self.glow.colors = [gift.color.withAlphaComponent(0.96).cgColor, gift.color.withAlphaComponent(0.14).cgColor]
        self.glow.startPoint = CGPoint(x: 0.46, y: 0.28)
        self.glow.endPoint = CGPoint(x: 1.15, y: 1.06)
        self.layer.addSublayer(self.glow)
        self.picture.image = UIImage(systemName: gift.symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 36, weight: .semibold))
        self.picture.contentMode = .scaleAspectFit
        self.picture.tintColor = .white
        self.sparkle.tintColor = UIColor.white.withAlphaComponent(0.65)
        self.sparkle.contentMode = .scaleAspectFit
        self.name.text = gift.name
        self.name.textColor = .white
        self.name.font = .systemFont(ofSize: 13, weight: .semibold)
        self.serial.text = "#\(edition)"
        self.serial.textColor = UIColor.white.withAlphaComponent(0.8)
        self.serial.font = .monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        for label in [self.name, self.serial] {
            label.adjustsFontSizeToFitWidth = true
            label.textAlignment = .center
            self.addSubview(label)
        }
        self.addSubview(self.picture)
        self.addSubview(self.sparkle)
    }

    required init?(coder: NSCoder) { return nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.glow.frame = self.bounds
        CATransaction.commit()
        self.picture.frame = CGRect(x: self.bounds.midX - 20, y: 14, width: 40, height: 39)
        self.sparkle.frame = CGRect(x: self.bounds.width - 18, y: 6, width: 12, height: 12)
        self.name.frame = CGRect(x: 4, y: 59, width: max(0, self.bounds.width - 8), height: 18)
        self.serial.frame = CGRect(x: 4, y: 77, width: max(0, self.bounds.width - 8), height: 16)
    }
}
