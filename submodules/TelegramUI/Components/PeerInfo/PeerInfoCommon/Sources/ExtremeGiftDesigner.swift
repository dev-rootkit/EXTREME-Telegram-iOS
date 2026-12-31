import UIKit
import AccountContext
import TelegramCore
import SwiftSignalKit

private enum ExtremePart: Int, CaseIterable {
    case model, backdrop, pattern
    var title: String {
        switch self {
        case .model: return "Модель"
        case .backdrop: return "Фон"
        case .pattern: return "Узор"
        }
    }

    func read(_ art: ExtremeArtwork) -> ExtremeAttribute? {
        switch self {
        case .model: return art.model
        case .backdrop: return art.backdrop
        case .pattern: return art.pattern
        }
    }
    func apply(_ value: ExtremeAttribute?, to art: inout ExtremeArtwork) {
        switch self {
        case .model: if let value { art.model = value }
        case .backdrop: art.backdrop = value
        case .pattern: art.pattern = value
        }
    }
    func accepts(_ value: ExtremeAttribute) -> Bool {
        switch self {
        case .model: return value.attributeType == .model
        case .backdrop: return value.attributeType == .backdrop
        case .pattern: return value.attributeType == .pattern
        }
    }
}

private final class ExtremeVariants: ExtremeGiftGrid {
    private let part: ExtremePart
    private let base: ExtremeArtwork
    private let options: [ExtremeAttribute?]
    private var filtered: [ExtremeAttribute?] = []
    private let onSelect: (ExtremeAttribute?) -> Void

    init(context: AccountContext, part: ExtremePart, base: ExtremeArtwork, options: [ExtremeAttribute?], onSelect: @escaping (ExtremeAttribute?) -> Void) {
        self.part = part
        self.base = base
        self.options = options
        self.onSelect = onSelect
        super.init(context: context)
        title = part.title
    }
    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        refresh()
    }
    override func refresh() {
        let filter = query
        filtered = options.filter { filter.isEmpty || ($0?.extremeName ?? "Нет").localizedCaseInsensitiveContains(filter) }
        display(emptyText: filtered.isEmpty ? "Ничего не найдено" : nil)
    }
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { filtered.count }
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt path: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "gift", for: path)
        guard let tile = cell as? ExtremeGiftCell else { return cell }
        let choice = filtered[path.item]
        var art = base
        part.apply(choice, to: &art)
        tile.artwork.configure(context: context, art: art, selected: choice == part.read(base))
        tile.caption.text = choice?.extremeName ?? "Нет"
        tile.accessibilityLabel = tile.caption.text
        tile.accessibilityTraits = choice == part.read(base) ? [.button, .selected] : .button
        return tile
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt path: IndexPath) {
        guard filtered.indices.contains(path.item) else { return }
        onSelect(filtered[path.item])
        navigationController?.popViewController(animated: true)
    }
}

final class ExtremeGiftDesigner: UITableViewController {
    private let context: AccountContext
    private let account: Int64
    private var draft: ExtremeGiftDraft
    private let initial: ExtremeArtwork
    private var options: [ExtremeAttribute] = []
    private let subscription = MetaDisposable()
    private let preview = ExtremeGiftView(frame: .zero)
    private var loading = false
    var onSave: (() -> Void)?

    init(context: AccountContext, draft: ExtremeGiftDraft) {
        self.context = context
        self.account = context.account.peerId.id._internalGetInt64Value()
        self.draft = draft
        self.initial = draft.art
        super.init(style: .insetGrouped)
        navigationItem.backButtonDisplayMode = .minimal
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(save))
    }
    required init?(coder: NSCoder) { return nil }
    deinit { subscription.dispose() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 224))
        preview.frame = CGRect(x: floor((header.bounds.width - 200) / 2), y: 12, width: 200, height: 200)
        preview.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin]
        header.addSubview(preview)
        tableView.tableHeaderView = header
        updateDraft()
        if draft.ordinaryPrice == nil { fetchOptions() }
    }

    private func fetchOptions() {
        loading = true
        tableView.reloadData()
        let signal = context.engine.payments.getStarGiftUpgradeAttributes(giftId: draft.giftId)
        |> timeout(18.0, queue: .mainQueue(), alternate: .single(nil))
        |> deliverOnMainQueue
        subscription.set(signal.start(next: { [weak self] value in
            guard let self else { return }
            self.loading = false
            if let value, !value.isEmpty {
                self.options = value.filter { $0.attributeType != .originalInfo }
            }
            self.tableView.reloadData()
        }))
    }

    private func variants(_ part: ExtremePart) -> [ExtremeAttribute?] {
        var result: [ExtremeAttribute?] = []
        if part != .model { result.append(nil) }
        if let original = part.read(initial) { result.append(original) }
        if let current = part.read(draft.art), !result.contains(current) { result.append(current) }
        let existing = result
        for item in options where part.accepts(item) && !existing.contains(item) { result.append(item) }
        return result
    }

    private func updateDraft() {
        title = draft.ordinaryPrice == nil ? "\(draft.title) #\(draft.number)" : draft.title
        preview.configure(context: context, art: draft.art, number: draft.ordinaryPrice == nil ? draft.number : nil, pinned: draft.pinned, animated: true)
        tableView.reloadData()
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        return draft.existing ? 3 : 2
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return draft.ordinaryPrice == nil ? 5 : 2 }
        if section == 1 { return draft.ordinaryPrice == nil && options.isEmpty ? 2 : 1 }
        return 1
    }
    override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        if draft.ordinaryPrice != nil { return nil }
        if section == 1 && options.isEmpty && !loading { return "Варианты недоступны. Можно сохранить текущий вид или повторить загрузку." }
        return nil
    }
    override func tableView(_ tableView: UITableView, cellForRowAt path: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
        var config = cell.defaultContentConfiguration()
        if path.section == 0 && path.row == (draft.ordinaryPrice == nil ? 4 : 1) {
            config.text = "Дата получения"
            config.secondaryText = DateFormatter.localizedString(from: Date(timeIntervalSince1970: TimeInterval(draft.receivedAt)), dateStyle: .medium, timeStyle: .short)
            cell.accessoryType = .disclosureIndicator
        } else if path.section == 0 && draft.ordinaryPrice != nil {
            config.text = "Название"
            config.secondaryText = draft.title
            cell.accessoryType = .disclosureIndicator
        } else if path.section == 0 {
            var editable = true
            if let part = ExtremePart(rawValue: path.row) {
                config.text = part.title
                config.secondaryText = part.read(draft.art)?.extremeName ?? "Нет"
                editable = editable && variants(part).count > 1
            } else {
                config.text = "Номер"
                config.secondaryText = "#\(draft.number)"
            }
            cell.accessoryType = editable ? .disclosureIndicator : .none
            if !editable { cell.selectionStyle = .none }
        } else if path.section == 1 {
            if path.row == 0 {
                config.text = "Закрепить в профиле"
                let control = UISwitch()
                control.isOn = draft.pinned
                control.addTarget(self, action: #selector(togglePin(_:)), for: .valueChanged)
                cell.accessoryView = control
                cell.selectionStyle = .none
            } else {
                config.text = loading ? "Загрузка вариантов…" : "Загрузить варианты ещё раз"
                config.textProperties.color = loading ? .secondaryLabel : view.tintColor
            }
        } else {
            config.text = "Убрать с витрины"
            config.textProperties.color = .systemRed
        }
        cell.contentConfiguration = config
        return cell
    }

    @objc private func togglePin(_ control: UISwitch) {
        draft.pinned = control.isOn
        preview.configure(context: context, art: draft.art, number: draft.ordinaryPrice == nil ? draft.number : nil, pinned: draft.pinned)
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt path: IndexPath) {
        tableView.deselectRow(at: path, animated: true)
        if path.section == 0 && path.row == (draft.ordinaryPrice == nil ? 4 : 1) {
            let picker = ExtremeDatePicker(kind: draft.ordinaryPrice == nil ? .collectible : .gift, current: draft.receivedAt) { [weak self] value in
                self?.draft.receivedAt = value
                self?.updateDraft()
            }
            navigationController?.pushViewController(picker, animated: true)
        } else if path.section == 0 && draft.ordinaryPrice != nil {
            extremeInput("Название", help: "До 64 символов", initial: draft.title, keyboard: .default) { [weak self] text in
                let name = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard (1...64).contains(name.count) else { self?.extremeNotice("Проверьте название."); return }
                self?.draft.title = name
                self?.updateDraft()
            }
        } else if path.section == 0 {
            if let part = ExtremePart(rawValue: path.row) {
                let values = variants(part)
                guard values.count > 1 else { return }
                let picker = ExtremeVariants(context: context, part: part, base: draft.art, options: values) { [weak self] value in
                    guard let self else { return }
                    part.apply(value, to: &self.draft.art)
                    self.updateDraft()
                }
                navigationController?.pushViewController(picker, animated: true)
            } else {
                extremeInput("Номер подарка", help: "От 1 до 999 999 999", initial: String(draft.number), keyboard: .numberPad) { [weak self] text in
                    guard let self else { return }
                    guard let number = Int32(text), (1...999999999).contains(number) else { self.extremeNotice("Проверьте номер подарка."); return }
                    self.draft.number = number
                    self.updateDraft()
                }
            }
        } else if path.section == 1 {
            if path.row == 1 && !loading { fetchOptions() }
        } else {
            let alert = UIAlertController(title: "Убрать подарок с витрины?", message: title, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
            alert.addAction(UIAlertAction(title: "Убрать", style: .destructive, handler: { [weak self] _ in
                guard let self else { return }
                var profile = ExtremeLocalProfile.load(self.account)
                profile.removeDecoration(self.draft.id)
                profile.save(self.account)
                self.navigationController?.popViewController(animated: true)
            }))
            present(alert, animated: true)
        }
    }

    @objc private func save() {
        var profile = ExtremeLocalProfile.load(account)
        do {
            let data = try JSONEncoder().encode(draft.art.attributes)
            let item = ExtremeLocalProfile.Decoration(id: draft.id, giftId: draft.giftId, title: draft.title, number: draft.number, pinned: draft.pinned, artwork: data, sourceSlug: draft.sourceSlug, receivedAt: draft.receivedAt, ordinaryPrice: draft.ordinaryPrice)
            guard item.design != nil else { throw ExtremeLocalProfile.ChangeError.invalid }
            try profile.put(item)
            profile.save(account)
            onSave?()
            navigationController?.popViewController(animated: true)
        } catch ExtremeLocalProfile.ChangeError.duplicate {
            extremeNotice("Этот номер уже занят в выбранной коллекции. Измените номер.")
        } catch ExtremeLocalProfile.ChangeError.pins {
            extremeNotice("Можно закрепить до шести подарков.")
        } catch ExtremeLocalProfile.ChangeError.full {
            extremeNotice("Витрина заполнена. Уберите один из подарков.")
        } catch {
            extremeNotice("Не удалось сохранить оформление.")
        }
    }
}
