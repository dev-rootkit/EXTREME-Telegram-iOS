import UIKit
import TelegramCore
import AccountContext
import ComponentFlow
import PeerInfoRatingComponent

extension UIViewController {
    func extremeNotice(_ message: String) {
        let prompt = UIAlertController(title: "EXTREME", message: message, preferredStyle: .alert)
        prompt.addAction(UIAlertAction(title: "Понятно", style: .default))
        present(prompt, animated: true)
    }

    func extremeInput(_ title: String, help: String, initial: String, keyboard: UIKeyboardType, submit: @escaping (String) -> Void) {
        let prompt = UIAlertController(title: title, message: help, preferredStyle: .alert)
        prompt.addTextField { field in
            field.text = initial
            field.autocapitalizationType = .none
            field.autocorrectionType = .no
            field.keyboardType = keyboard
            field.clearButtonMode = .whileEditing
        }
        prompt.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        prompt.addAction(UIAlertAction(title: "Готово", style: .default, handler: { [weak prompt] _ in
            let value = prompt?.textFields?.first?.text ?? ""
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { submit(value.trimmingCharacters(in: .whitespacesAndNewlines)) }
        }))
        present(prompt, animated: true)
    }
}

public final class ExtremeProfileEditor: UITableViewController {
    private let context: AccountContext
    private let account: Int64
    private var profile: ExtremeLocalProfile
    private let colors: (UINavigationController, Int64) -> Void
    private enum Field: Int {
        case link, gifts, addName, anonymous, names, phone, level, progress, stars, gram
        case gradients, particles, glow, motion, colors, reset
    }
    private let sections: [[Field]] = [
        [.link, .gifts], [.addName, .anonymous, .names, .phone], [.level, .progress, .stars, .gram],
        [.gradients, .particles, .glow, .motion, .colors], [.reset]
    ]

    public init(context: AccountContext, colors: @escaping (UINavigationController, Int64) -> Void) {
        self.colors = colors
        self.context = context
        let account = context.account.peerId.id._internalGetInt64Value()
        self.account = account
        self.profile = ExtremeLocalProfile.load(account)
        super.init(style: .insetGrouped)
        title = "Visuals"
        navigationItem.backButtonDisplayMode = .minimal
    }

    public required init?(coder: NSCoder) { return nil }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        profile = ExtremeLocalProfile.load(account)
        tableView.reloadData()
    }

    public override func numberOfSections(in tableView: UITableView) -> Int { sections.count }
    public override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].count }
    public override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        switch section {
        case 0: return "Подарки видны только на этом устройстве. Закреплённые идут первыми, затем по дате от старых к новым."
        case 1: return "Первое имя будет основным. Очистите поле, чтобы вернуть данные Telegram."
        case 2: return "Демонстрационные балансы не меняют реальные средства."
        case 3: return "При экономии заряда и уменьшении движения анимация останавливается."
        default: return nil
        }
    }

    public override func tableView(_ tableView: UITableView, cellForRowAt path: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        let field = sections[path.section][path.row]
        var config = cell.defaultContentConfiguration()
        let symbol: String
        cell.accessoryType = .disclosureIndicator
        switch field {
        case .link:
            symbol = "link"
            config.text = "Добавить подарок по ссылке"
        case .addName:
            symbol = "plus.circle"
            config.text = "Добавить юзернейм"
            config.secondaryText = "@имя и стоимость"
        case .progress:
            symbol = "chart.bar.fill"
            config.text = "Прогресс уровня"
            config.secondaryText = profile.progress
        case .stars:
            symbol = "star.fill"
            config.text = "Баланс Stars"
            config.secondaryText = profile.stars
        case .gram:
            symbol = "creditcard.fill"
            config.text = "Карта GRAM"
            config.secondaryText = profile.gram
        case .gradients, .particles, .glow, .motion:
            let control = UISwitch()
            switch field {
            case .gradients:
                symbol = "circle.lefthalf.filled"
                config.text = "Градиенты"
                let style = UserDefaults.standard.string(forKey: "EXTREME.backdrop.\(account)") ?? "off"
                control.isOn = profile.gradients ?? (style != "off")
            case .particles:
                symbol = "sparkles"
                config.text = "Частицы"
                control.isOn = profile.particles == true
            case .glow:
                symbol = "sun.max"
                config.text = "Свечение"
                control.isOn = profile.glow == true
            default:
                symbol = "waveform"
                config.text = "Анимированные обои"
                control.isOn = profile.motion ?? true
            }
            control.tag = field.rawValue
            control.addTarget(self, action: #selector(toggleEffect(_:)), for: .valueChanged)
            cell.accessoryView = control
            cell.selectionStyle = .none
        case .colors:
            symbol = "paintpalette"
            config.text = "Цвет обоев"
        case .names:
            symbol = "at"
            config.text = "Юзернеймы"
            config.secondaryText = profile.handles.isEmpty ? nil : profile.handles.joined(separator: ", ")
        case .phone:
            symbol = "phone"
            config.text = "Номера"
            config.secondaryText = profile.numbers.isEmpty ? nil : profile.numbers.joined(separator: ", ")
        case .anonymous:
            symbol = "number"
            config.text = "Добавить номер и стоимость"
            config.secondaryText = "+888 •••• ••••"
        case .level:
            symbol = "star.circle"
            config.text = "Уровень профиля"
            config.secondaryText = profile.level.map { String($0) }
        case .gifts:
            symbol = "gift"
            config.text = "Подарки"
            config.secondaryText = profile.items.isEmpty ? "Открыть каталог" : "На витрине · \(profile.items.count)"
        case .reset:
            symbol = "arrow.counterclockwise"
            config.text = "Сбросить оформление"
            config.textProperties.color = .systemRed
            cell.accessoryType = .none
        }
        config.image = UIImage(systemName: symbol)
        config.imageProperties.tintColor = field == .reset ? .systemRed : view.tintColor
        config.secondaryTextProperties.color = .secondaryLabel
        cell.contentConfiguration = config
        return cell
    }

    public override func tableView(_ tableView: UITableView, didSelectRowAt path: IndexPath) {
        tableView.deselectRow(at: path, animated: true)
        let field = sections[path.section][path.row]
        switch field {
        case .link, .gifts:
            let gallery = ExtremeGiftGallery(context: context)
            gallery.promptOnOpen = field == .link
            navigationController?.pushViewController(gallery, animated: true)
        case .gradients, .particles, .glow, .motion: return
        case .colors:
            if let nav = navigationController { colors(nav, account) }
        case .stars, .gram, .progress:
            enterValue(field)
        case .anonymous, .addName:
            enterCollectible(phone: field == .anonymous)
        case .level:
            navigationController?.pushViewController(ExtremeLevels(account: account), animated: true)
        case .names, .phone:
            let names = field == .names
            let help = names ? "До \(ExtremeLocalProfile.maxHandles) имён через запятую. Латиница, цифры и _." : "До трёх номеров через запятую, от 3 до 15 цифр."
            let initial = (names ? profile.handles : profile.numbers).joined(separator: ", ")
            extremeInput(names ? "Юзернеймы" : "Номера", help: help, initial: initial, keyboard: .asciiCapable) { [weak self] value in
                guard let self, self.viewIfLoaded?.window != nil else { return }
                var updated = ExtremeLocalProfile.load(self.account)
                guard let values = ExtremeLocalProfile.parse(value, phones: !names) else { self.extremeNotice(help); return }
                if names { updated.handles = values } else { updated.numbers = values }
                updated.removeUnusedPrices()
                if !value.isEmpty { updated.enabled = true }
                let added = values.map(ExtremeLocalProfile.priceKey).filter { updated.aliasDates?[$0] == nil }
                self.chooseDates(added[...], updated: updated)
            }
        case .reset:
            let alert = UIAlertController(title: "Удалить локальное оформление?", message: "Это очистит витрину, номера, имена и уровень только в EXTREME.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
            alert.addAction(UIAlertAction(title: "Сбросить", style: .destructive, handler: { [weak self] _ in
                guard let self else { return }
                UserDefaults.standard.removeObject(forKey: "EXTREME.backdrop.\(self.account)")
                self.apply(ExtremeLocalProfile())
            }))
            present(alert, animated: true)
        }
    }

    @objc private func toggleEffect(_ control: UISwitch) {
        guard let field = Field(rawValue: control.tag) else { return }
        switch field {
        case .gradients: profile.gradients = control.isOn
        case .particles: profile.particles = control.isOn
        case .glow: profile.glow = control.isOn
        case .motion:
            profile.motion = control.isOn
            if control.isOn && profile.particles != true && profile.glow != true && profile.gradients != true {
                profile.gradients = true
            }
        default: return
        }
        apply(profile)
    }

    private func enterValue(_ field: Field) {
        let prompt: (String, String, String?, UIKeyboardType)
        switch field {
        case .progress: prompt = ("Прогресс уровня", "Например, 250/1000", profile.progress, .numbersAndPunctuation)
        case .gram: prompt = ("Карта GRAM", "Баланс в GRAM, до 9 знаков после запятой", profile.gram, .decimalPad)
        default: prompt = ("Баланс Stars", "Число на экране Telegram Stars. Доступный для оплаты баланс не изменится", profile.stars, .numberPad)
        }
        extremeInput(prompt.0, help: prompt.1 + ". Очистите поле для сброса.", initial: prompt.2 ?? "", keyboard: prompt.3) { [weak self] value in
            guard let self, self.viewIfLoaded?.window != nil else { return }
            var updated = ExtremeLocalProfile.load(self.account)
            if value.isEmpty {
                if field == .progress { updated.progress = nil }
                else if field == .gram { updated.gram = nil }
                else { updated.stars = nil }
            } else {
                updated.enabled = true
                if field == .progress, let fraction = ExtremeLocalProfile.parseProgress(value) {
                    updated.progress = fraction
                } else if field == .gram, ExtremeLocalProfile.nano(value) != nil {
                    updated.gram = value
                } else if field == .stars, value.count <= 12, value.allSatisfy({ $0.isASCII && $0.isNumber }) {
                    updated.stars = value
                } else { self.extremeNotice(prompt.1); return }
            }
            self.apply(updated)
        }
    }

    private func enterCollectible(phone: Bool) {
        let prompt = UIAlertController(title: phone ? "Номер +888" : "Коллекционное имя", message: "Повторный ввод обновит цену и поставит элемент первым. Стоимость видна только вам.", preferredStyle: .alert)
        prompt.addTextField { field in
            field.placeholder = phone ? "8 цифр или +888…" : "@username"
            field.autocapitalizationType = .none
            field.autocorrectionType = .no
            field.keyboardType = phone ? .phonePad : .asciiCapable
        }
        prompt.addTextField { field in
            field.placeholder = "Стоимость в TON"
            field.keyboardType = .decimalPad
        }
        prompt.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        prompt.addAction(UIAlertAction(title: "Готово", style: .default, handler: { [weak self, weak prompt] _ in
            let raw = prompt?.textFields?.first?.text ?? ""
            let price = (prompt?.textFields?.last?.text ?? "").trimmingCharacters(in: .whitespaces)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                guard let self, self.viewIfLoaded?.window != nil else { return }
                let parsed = ExtremeLocalProfile.parse(raw, phones: false)
                let candidate = phone ? ExtremeLocalProfile.anonymousNumber(raw) : (parsed?.count == 1 ? parsed?.first : nil)
                guard let value = candidate, price.isEmpty || ExtremeLocalProfile.nano(price) != nil else {
                    self.extremeNotice("Проверьте значение и стоимость. Для номера нужны восемь цифр после +888.")
                    return
                }
                var updated = ExtremeLocalProfile.load(self.account)
                let key = ExtremeLocalProfile.priceKey(value)
                let rest = (phone ? updated.numbers : updated.handles).filter { ExtremeLocalProfile.priceKey($0) != key }
                let limit = phone ? 3 : ExtremeLocalProfile.maxHandles
                guard rest.count < limit else { self.extremeNotice("Уберите один элемент из списка. Максимум \(limit)."); return }
                if phone { updated.numbers = [value] + rest } else { updated.handles = [value] + rest }
                var prices = updated.prices ?? [:]
                prices[key] = price.isEmpty ? nil : price
                updated.prices = prices
                updated.enabled = true
                self.chooseDates([key][...], updated: updated)
            }
        }))
        present(prompt, animated: true)
    }

    private func chooseDates(_ keys: ArraySlice<String>, updated: ExtremeLocalProfile) {
        guard let key = keys.first else { apply(updated); return }
        let picker = ExtremeDatePicker(kind: .alias, current: updated.aliasDates?[key]) { [weak self] date in
            guard let self, self.navigationController?.topViewController === self else { return }
            var value = updated
            var dates = value.aliasDates ?? [:]
            dates[key] = date
            value.aliasDates = dates
            self.chooseDates(keys.dropFirst(), updated: value)
        }
        navigationController?.pushViewController(picker, animated: true)
    }

    private func apply(_ value: ExtremeLocalProfile) {
        profile = value
        value.save(account)
        tableView.reloadData()
    }
}

private final class ExtremeLevels: UICollectionViewController, UICollectionViewDelegateFlowLayout {
    private let account: Int64
    private let selectedLevel: Int?

    init(account: Int64) {
        self.account = account
        self.selectedLevel = ExtremeLocalProfile.load(account).level
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 0
        layout.minimumLineSpacing = 2
        layout.sectionInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        super.init(collectionViewLayout: layout)
        title = "Уровень"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Сбросить", style: .plain, target: self, action: #selector(reset))
    }

    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.backgroundColor = .systemGroupedBackground
        collectionView.register(ExtremeLevelCell.self, forCellWithReuseIdentifier: "badge")
    }
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        ExtremeLocalProfile.levels.count + 1
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt path: IndexPath) -> CGSize {
        let width = max(1, collectionView.bounds.width - collectionView.adjustedContentInset.left - collectionView.adjustedContentInset.right - 16)
        let columns = width >= 340 ? 10 : 5
        return CGSize(width: floor(width / CGFloat(columns)), height: 46)
    }
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt path: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "badge", for: path)
        // Leave the zero slot empty so each decade starts on the left.
        cell.contentView.isHidden = path.item == 0
        cell.isAccessibilityElement = path.item != 0
        if path.item > 0 {
            (cell as? ExtremeLevelCell)?.show(path.item, selected: selectedLevel == path.item)
        }
        return cell
    }
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt path: IndexPath) {
        if ExtremeLocalProfile.levels.contains(path.item) { choose(path.item) }
    }
    @objc private func reset() { choose(nil) }
    private func choose(_ level: Int?) {
        var value = ExtremeLocalProfile.load(account)
        value.level = level
        if level != nil { value.enabled = true }
        value.save(account)
        navigationController?.popViewController(animated: true)
    }
}

private final class ExtremeLevelCell: UICollectionViewCell {
    private let badge = ComponentView<Empty>()
    func show(_ level: Int, selected: Bool) {
        isAccessibilityElement = true
        accessibilityLabel = "Уровень \(level)"
        accessibilityTraits = selected ? [.button, .selected] : .button
        contentView.backgroundColor = selected ? tintColor.withAlphaComponent(0.18) : .clear
        contentView.layer.cornerRadius = 12
        let fill: UIColor = selected ? .systemIndigo : (traitCollection.userInterfaceStyle == .dark ? .white : .black)
        let ink: UIColor = selected || traitCollection.userInterfaceStyle != .dark ? .white : .black
        let component = PeerInfoRatingComponent(backgroundColor: fill, borderColor: .clear, foregroundColor: ink, level: level, action: {})
        let size = badge.update(transition: .immediate, component: AnyComponent(component), environment: {}, containerSize: CGSize(width: 44, height: 44))
        if let view = badge.view {
            view.isUserInteractionEnabled = false
            if view.superview == nil { contentView.addSubview(view) }
            view.bounds = CGRect(origin: .zero, size: size)
            view.center = CGPoint(x: contentView.bounds.midX, y: contentView.bounds.midY)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        badge.view?.center = CGPoint(x: contentView.bounds.midX, y: contentView.bounds.midY)
    }
}
