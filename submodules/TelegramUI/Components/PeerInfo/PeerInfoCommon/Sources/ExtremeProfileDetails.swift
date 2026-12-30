import UIKit
import TelegramPresentationData

extension ExtremeLocalProfile {
    public struct DisplayRow {
        public let id: String
        public let label: String
        public let value: String
        let detail: String
        let symbol: String
        var fraction: Float? = nil

        public func present(from view: UIView) {
            guard var host = view.window?.rootViewController else { return }
            while let next = host.presentedViewController { host = next }
            guard !host.isBeingDismissed, !(host is UIAlertController) else { return }
            let card = ExtremeDetailSheet(row: self)
            card.modalPresentationStyle = .pageSheet
            if let sheet = card.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
                sheet.preferredCornerRadius = 24
            }
            host.present(card, animated: true)
        }
    }

    public var hasShelf: Bool { enabled && (!items.isEmpty || !gifts.isEmpty) }

    public var levelRow: DisplayRow? {
        guard enabled, activeLevel != nil || progress != nil else { return nil }
        let title = activeLevel.map { "Уровень \($0)" } ?? "Прогресс уровня"
        var row = DisplayRow(id: "extreme.level", label: title, value: progress ?? title, detail: title, symbol: "star.circle.fill")
        if let progress, let parsed = Self.parseProgress(progress) {
            let parts = parsed.split(separator: "/").compactMap { Float(String($0)) }
            if parts.count == 2 { row.fraction = parts[0] / parts[1] }
        }
        return row
    }
    public var gramRow: DisplayRow? {
        guard activeGram != nil, let gram else { return nil }
        return DisplayRow(id: "extreme.gram", label: "Карта GRAM", value: gram + " GRAM", detail: "Карта GRAM", symbol: "creditcard.fill")
    }
    public func displayRows(strings: PresentationStrings, includeGram: Bool) -> [DisplayRow] {
        guard enabled else { return [] }
        var result: [DisplayRow] = []
        for (index, value) in (numbers + handles).enumerated() {
            let phone = value.hasPrefix("+")
            let label = phone ? (value.hasPrefix("+888") ? strings.UserInfo_AnonymousNumberLabel : strings.ContactInfo_PhoneLabelMobile) : strings.Profile_Username
            let price = prices?[Self.priceKey(value)]
            let caption = price.map { "Стоимость · \($0) TON" } ?? label
            result.append(DisplayRow(id: "extreme.alias.\(index)", label: label, value: value, detail: caption, symbol: phone ? "phone.fill" : "at"))
        }
        if progress != nil, let levelRow { result.append(levelRow) }
        if includeGram, let gramRow { result.append(gramRow) }
        if let stars {
            result.append(DisplayRow(id: "extreme.stars", label: "Баланс Stars", value: "★ \(stars)", detail: "Telegram Stars", symbol: "star.fill"))
        }
        return result
    }
}

private final class ExtremeDetailSheet: UIViewController {
    private let row: ExtremeLocalProfile.DisplayRow
    init(row: ExtremeLocalProfile.DisplayRow) {
        self.row = row
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        let icon = UIImageView(image: UIImage(systemName: row.symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 44, weight: .semibold)))
        icon.contentMode = .scaleAspectFit
        icon.tintColor = row.symbol.hasPrefix("star") ? .systemOrange : .systemBlue
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        stack.addArrangedSubview(icon)
        func line(_ value: String, _ style: UIFont.TextStyle, color: UIColor) {
            let label = UILabel()
            label.font = .preferredFont(forTextStyle: style)
            label.adjustsFontForContentSizeCategory = true
            label.numberOfLines = 0
            label.textAlignment = .center
            label.textColor = color
            label.text = value
            stack.addArrangedSubview(label)
        }
        line(row.value, .title1, color: .label)
        if let fraction = row.fraction {
            let bar = UIProgressView(progressViewStyle: .default)
            bar.progress = fraction
            stack.addArrangedSubview(bar)
        }
        if row.detail != row.value { line(row.detail, .headline, color: .label) }
        line("EXTREME · Локальное оформление", .footnote, color: .secondaryLabel)
        let done = UIButton(configuration: .filled(), primaryAction: UIAction(title: "Готово") { [weak self] _ in self?.dismiss(animated: true) })
        stack.addArrangedSubview(done)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 42),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -52),
            stack.centerXAnchor.constraint(equalTo: scroll.frameLayoutGuide.centerXAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 26),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -26)
        ])
    }
}
