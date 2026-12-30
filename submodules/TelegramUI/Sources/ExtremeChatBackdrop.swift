import UIKit
import PeerInfoCommon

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

    private let account: Int64
    private var lights: [CAGradientLayer] = []
    private var lastSize: CGSize = .zero
    private var active = false
    private var particles: [CALayer] = []
    private var bloom: CAGradientLayer?
    private var shouldAnimate = true

    static func style(_ account: Int64) -> Style {
        let settings = ExtremeLocalProfile.load(account)
        if settings.gradients == false { return .off }
        let stored = Style(rawValue: UserDefaults.standard.string(forKey: "EXTREME.backdrop.\(account)") ?? "") ?? .off
        return settings.gradients == true && stored == .off ? .iris : stored
    }

    static func select(_ style: Style, account: Int64) {
        UserDefaults.standard.set(style.rawValue, forKey: "EXTREME.backdrop.\(account)")
        var settings = ExtremeLocalProfile.load(account)
        settings.gradients = style != .off
        settings.save(account)
    }

    init(account: Int64, frame: CGRect) {
        self.account = account
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.accessibilityElementsHidden = true
        self.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.clipsToBounds = true
        let center = NotificationCenter.default
        for event in [ExtremeLocalProfile.changed, UIAccessibility.reduceMotionStatusDidChangeNotification, Notification.Name.NSProcessInfoPowerStateDidChange] {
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
        for particle in self.particles { particle.removeFromSuperlayer() }
        self.particles.removeAll()
        self.bloom?.removeFromSuperlayer()
        self.bloom = nil
        guard self.window != nil else { return }
        let settings = ExtremeLocalProfile.load(self.account)
        self.shouldAnimate = settings.motion ?? true
        let style = Self.style(self.account)
        let accent = style.colors.first ?? UIColor.systemIndigo
        if settings.glow == true {
            let glow = CAGradientLayer()
            glow.type = .radial
            glow.startPoint = CGPoint(x: 0.5, y: 0.5)
            glow.endPoint = CGPoint(x: 1.0, y: 1.0)
            glow.colors = [accent.withAlphaComponent(0.42).cgColor, accent.withAlphaComponent(0).cgColor]
            self.layer.addSublayer(glow)
            self.bloom = glow
        }
        if settings.particles == true {
            for index in 0..<24 {
                let particle = CALayer()
                let side = CGFloat(index % 3 + 1)
                particle.bounds = CGRect(x: 0, y: 0, width: side, height: side)
                particle.cornerRadius = side / 2
                particle.backgroundColor = (index.isMultiple(of: 2) ? UIColor.white : accent).cgColor
                particle.opacity = 0.46
                self.layer.addSublayer(particle)
                self.particles.append(particle)
            }
        }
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
        let animate = self.shouldAnimate && self.active && !UIAccessibility.isReduceMotionEnabled && !ProcessInfo.processInfo.isLowPowerModeEnabled
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        if let glow = self.bloom {
            glow.frame = CGRect(x: -size.width * 0.2, y: size.height * 0.62, width: size.width * 1.4, height: size.height * 0.65)
            if animate {
                let pulse = CABasicAnimation(keyPath: "opacity")
                pulse.fromValue = 0.45
                pulse.toValue = 1.0
                pulse.duration = 4.5
                pulse.autoreverses = true
                pulse.repeatCount = .infinity
                glow.add(pulse, forKey: "breathe")
            }
        }
        for (index, dot) in self.particles.enumerated() {
            let x = size.width * CGFloat((index * 47 + 13) % 101) / 101
            let y = size.height * CGFloat((index * 29 + 7) % 103) / 103
            dot.position = CGPoint(x: x, y: y)
            if animate {
                let lift = CABasicAnimation(keyPath: "position.y")
                lift.fromValue = size.height + 5
                lift.toValue = -5
                lift.duration = Double(16 + index % 12)
                lift.timeOffset = lift.duration * Double(1 - y / size.height)
                lift.repeatCount = .infinity
                dot.add(lift, forKey: "rise")
            }
        }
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
