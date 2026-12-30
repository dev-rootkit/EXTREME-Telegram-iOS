import UIKit

/// A tint inside the wallpaper only. History, input controls and the user's wallpaper stay intact.
final class ExtremeChatBackdrop: UIView {
    enum Style: String, CaseIterable {
        case off, iris, lagoon, sunset

        var title: String {
            switch self {
            case .off: return "Исходный фон"
            case .iris: return "Iris · Фиолетовый"
            case .lagoon: return "Lagoon · Бирюзовый"
            case .sunset: return "Sunset · Закат"
            }
        }

        var colors: [UIColor] {
            switch self {
            case .off: return []
            case .iris: return [.systemPurple, .systemIndigo]
            case .lagoon: return [.systemTeal, .systemBlue]
            case .sunset: return [.systemOrange, .systemPink]
            }
        }
    }

    private static let changed = Notification.Name("EXTREME.backdropChanged")
    private let account: Int64
    private var lights: [CAGradientLayer] = []
    private var lastSize: CGSize = .zero
    private var active = false

    static func style(_ account: Int64) -> Style {
        Style(rawValue: UserDefaults.standard.string(forKey: "EXTREME.backdrop.\(account)") ?? "") ?? .off
    }

    static func select(_ style: Style, account: Int64) {
        UserDefaults.standard.set(style.rawValue, forKey: "EXTREME.backdrop.\(account)")
        NotificationCenter.default.post(name: changed, object: nil)
    }

    init(account: Int64, frame: CGRect) {
        self.account = account
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.accessibilityElementsHidden = true
        self.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.clipsToBounds = true
        let center = NotificationCenter.default
        for event in [Self.changed, UIAccessibility.reduceMotionStatusDidChangeNotification, Notification.Name.NSProcessInfoPowerStateDidChange] {
            center.addObserver(self, selector: #selector(self.refresh), name: event, object: nil)
        }
        center.addObserver(self, selector: #selector(self.pauseLights), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(self.resumeLights), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    required init?(coder: NSCoder) { return nil }

    deinit { NotificationCenter.default.removeObserver(self) }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        self.active = self.window != nil && UIApplication.shared.applicationState == .active
        self.refresh()
    }

    @objc private func pauseLights() {
        self.active = false
        self.refresh()
    }

    @objc private func resumeLights() {
        self.active = self.window != nil
        self.refresh()
    }

    @objc private func refresh() {
        for light in self.lights { light.removeFromSuperlayer() }
        self.lights.removeAll()
        guard self.window != nil else { return }
        let style = Self.style(self.account)
        for color in style.colors {
            let light = CAGradientLayer()
            light.type = .radial
            light.startPoint = CGPoint(x: 0.5, y: 0.5)
            light.endPoint = CGPoint(x: 1, y: 1)
            light.colors = [color.withAlphaComponent(0.35).cgColor, color.withAlphaComponent(0).cgColor]
            self.layer.addSublayer(light)
            self.lights.append(light)
        }
        self.lastSize = .zero
        self.setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = self.bounds.size
        guard size != self.lastSize, size.width > 0, size.height > 0 else { return }
        self.lastSize = size
        let animate = self.active && !UIAccessibility.isReduceMotionEnabled && !ProcessInfo.processInfo.isLowPowerModeEnabled
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        for (index, light) in self.lights.enumerated() {
            let top = index == 0
            let start = CGPoint(x: size.width * (top ? 0.12 : 0.88), y: size.height * (top ? 0.23 : 0.77))
            light.bounds = CGRect(x: 0, y: 0, width: size.width * 1.65, height: size.height * 1.22)
            light.position = start
            light.removeAnimation(forKey: "drift")
            if animate {
                let motion = CABasicAnimation(keyPath: "position")
                motion.fromValue = NSValue(cgPoint: start)
                motion.toValue = NSValue(cgPoint: CGPoint(x: size.width - start.x, y: size.height * (top ? 0.42 : 0.58)))
                motion.duration = top ? 11 : 15
                motion.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                motion.autoreverses = true
                motion.repeatCount = .infinity
                light.add(motion, forKey: "drift")
            }
        }
    }
}
