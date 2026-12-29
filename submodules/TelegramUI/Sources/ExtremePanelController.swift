import UIKit
import EXTREME

final class ExtremePanelController: UITableViewController {
    struct Row {
        let icon: String
        let color: UIColor
        let title: String
        let detail: String?
        let selected: Bool?
        let action: (ExtremePanelController) -> Void

        init(_ icon: String, _ color: UIColor, _ title: String, _ detail: String? = nil, selected: Bool? = nil, action: @escaping (ExtremePanelController) -> Void) {
            self.icon = icon
            self.color = color
            self.title = title
            self.detail = detail
            self.selected = selected
            self.action = action
        }
    }

    struct Group {
        let title: String
        let rows: [Row]
        let note: String?

        init(_ title: String, _ rows: [Row], note: String? = nil) {
            self.title = title
            self.rows = rows
            self.note = note
        }
    }

    var branded = false
    var groups: [Group] = [] {
        didSet { if self.isViewLoaded { self.tableView.reloadData() } }
    }

    func sheet(dark: Bool) -> UINavigationController {
        let nav = UINavigationController(rootViewController: self)
        nav.overrideUserInterfaceStyle = dark ? .dark : .light
        nav.modalPresentationStyle = .pageSheet
        nav.view.tintColor = .systemIndigo
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 26
        }
        return nav
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.backButtonDisplayMode = .minimal
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(self.closePanel))
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 62
        if self.branded {
            self.tableView.backgroundColor = UIColor(red: 0.04, green: 0.034, blue: 0.08, alpha: 1)
            self.tableView.separatorColor = UIColor.white.withAlphaComponent(0.09)
            if let data = Data(base64Encoded: ExtremeHub.logo), let image = UIImage(data: data) {
                let header = UIImageView(image: image)
                header.frame = CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 174)
                header.contentMode = .scaleAspectFit
                header.accessibilityLabel = "EXTREME"
                self.tableView.tableHeaderView = header
                self.navigationItem.title = ""
            }
        }
    }

    @objc private func closePanel() {
        self.navigationController?.dismiss(animated: true)
    }

    func finish(_ action: @escaping () -> Void) {
        guard let nav = self.navigationController, !nav.isBeingDismissed else { return }
        nav.dismiss(animated: true, completion: action)
    }

    override func numberOfSections(in tableView: UITableView) -> Int { self.groups.count }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { self.groups[section].rows.count }
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { self.groups[section].title }
    override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? { self.groups[section].note }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = self.groups[indexPath.section].rows[indexPath.row]
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        var content = UIListContentConfiguration.subtitleCell()
        content.text = row.title
        content.textProperties.numberOfLines = 0
        content.textProperties.font = .preferredFont(forTextStyle: .headline)
        content.secondaryText = row.detail
        content.secondaryTextProperties.numberOfLines = 0
        content.secondaryTextProperties.color = .secondaryLabel
        content.secondaryTextProperties.font = .preferredFont(forTextStyle: .subheadline)
        content.image = UIImage(systemName: row.icon)
        content.imageProperties.tintColor = row.color
        content.imageProperties.reservedLayoutSize = CGSize(width: 28, height: 28)
        content.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 12)
        cell.contentConfiguration = content
        cell.tintColor = row.color
        if self.branded {
            cell.backgroundColor = UIColor(red: 0.116, green: 0.096, blue: 0.174, alpha: 1)
            content.secondaryTextProperties.color = UIColor(red: 0.68, green: 0.64, blue: 0.78, alpha: 1)
            cell.contentConfiguration = content
        }
        if let selected = row.selected {
            cell.accessoryType = selected ? .checkmark : .none
            if selected { cell.accessibilityTraits.insert(.selected) }
        } else {
            cell.accessoryType = .disclosureIndicator
        }
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        self.groups[indexPath.section].rows[indexPath.row].action(self)
    }
}

final class ExtremeTestController: UIViewController, UITextFieldDelegate {
    private let phrase = UITextField()
    private let status = UILabel()
    private let counter = UILabel()
    private let progress = UIProgressView(progressViewStyle: .default)
    private let start = UIButton(type: .system)
    private let stages = ["Сопряжение A ↔ B", "Сверка отпечатков", "CE · кодирование", "E · шифрование", "E+CE · оба режима", "Удаление тестовых данных"]
    private var labels: [UILabel] = []
    private var running = false
    private var completed = 0

    private func label(_ text: String, _ style: UIFont.TextStyle, _ color: UIColor = .label) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        return label
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Локальный тест"
        self.view.backgroundColor = .systemGroupedBackground
        let scroll = UIScrollView()
        scroll.keyboardDismissMode = .interactive
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(scroll)
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: self.view.keyboardLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
        stack.addArrangedSubview(self.label("Два участника на одном iPhone", .title2))
        stack.addArrangedSubview(self.label("A отправит фразу, B прочитает её и ответит. Всё происходит на устройстве, без отправки в Telegram.", .subheadline, .secondaryLabel))
        self.phrase.text = "Привет, EXTREME!"
        self.phrase.placeholder = "Короткая тестовая фраза"
        self.phrase.accessibilityLabel = "Тестовая фраза"
        self.phrase.font = .preferredFont(forTextStyle: .body)
        self.phrase.adjustsFontForContentSizeCategory = true
        self.phrase.autocorrectionType = .no
        self.phrase.clearButtonMode = .whileEditing
        self.phrase.returnKeyType = .done
        self.phrase.delegate = self
        self.phrase.borderStyle = .roundedRect
        self.phrase.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        self.phrase.addTarget(self, action: #selector(self.edited), for: .editingChanged)
        stack.addArrangedSubview(self.phrase)
        self.counter.font = .preferredFont(forTextStyle: .footnote)
        self.counter.numberOfLines = 0
        stack.addArrangedSubview(self.counter)
        var configuration = UIButton.Configuration.filled()
        configuration.cornerStyle = .large
        configuration.buttonSize = .large
        configuration.baseBackgroundColor = .systemIndigo
        configuration.title = "Запустить проверку"
        self.start.configuration = configuration
        self.start.addTarget(self, action: #selector(self.runTest), for: .touchUpInside)
        stack.addArrangedSubview(self.start)
        self.status.font = .preferredFont(forTextStyle: .headline)
        self.status.adjustsFontForContentSizeCategory = true
        self.status.numberOfLines = 0
        stack.addArrangedSubview(self.status)
        stack.addArrangedSubview(self.progress)
        let card = UIStackView()
        card.axis = .vertical
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 18
        card.spacing = 14
        card.isLayoutMarginsRelativeArrangement = true
        card.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        stack.addArrangedSubview(card)
        for stage in self.stages {
            let item = self.label(stage, .body)
            self.labels.append(item)
            card.addArrangedSubview(item)
        }
        stack.addArrangedSubview(self.label("Для E и E+CE\nA → B   ChaCha20-Poly1305\nB → A   AES-256-GCM\n\nCE только кодирует текст. Проверка не меняет ключи чата или выбранный алгоритм.", .footnote, .secondaryLabel))
        self.edited()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    @objc private func edited() {
        let text = self.phrase.text ?? ""
        let count = text.utf8.count
        self.counter.text = "\(count) / 96 байт · Используйте вымышленную фразу"
        self.counter.textColor = count > 96 ? .systemRed : .secondaryLabel
        self.start.isEnabled = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && count <= 96
        self.completed = 0
        self.render()
    }

    private func render(error: String? = nil) {
        let done = self.completed == self.stages.count
        self.progress.progress = Float(self.completed) / Float(self.stages.count)
        self.status.text = error ?? (done ? "Все проверки пройдены" : (self.running ? "Выполнено \(self.completed) из \(self.stages.count)" : "Этапы проверки"))
        self.status.textColor = error != nil ? .systemRed : (done ? .systemGreen : .label)
        for (index, item) in self.labels.enumerated() {
            let passed = index < self.completed
            let current = index == self.completed
            let mark = passed ? "✓" : (current && error != nil ? "×" : (current && self.running ? "…" : "○"))
            item.text = mark + "   " + self.stages[index]
            item.textColor = passed ? .systemGreen : (current && error != nil ? .systemRed : .label)
        }
    }

    @objc private func runTest() {
        guard !self.running, self.start.isEnabled, let text = self.phrase.text else { return }
        self.view.endEditing(true)
        self.running = true
        self.completed = 0
        self.start.isEnabled = false
        self.phrase.isEnabled = false
        self.start.configuration?.showsActivityIndicator = true
        self.render()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let message: String?
            do {
                _ = try EXTREMELocalTest.run(text: text) { [weak self] count in
                    DispatchQueue.main.async { [weak self] in
                        self?.completed = count
                        self?.render()
                    }
                }
                message = nil
            } catch let failure as EXTREMELocalTest.Failure {
                message = "Ошибка · " + failure.stage
            } catch {
                message = "Проверка прервана"
            }
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.running = false
                self.start.isEnabled = true
                self.phrase.isEnabled = true
                self.start.configuration?.showsActivityIndicator = false
                self.start.configuration?.title = "Повторить"
                if message == nil { self.completed = self.stages.count }
                self.render(error: message)
                UIAccessibility.post(notification: .announcement, argument: self.status.text)
            }
        }
    }
}
