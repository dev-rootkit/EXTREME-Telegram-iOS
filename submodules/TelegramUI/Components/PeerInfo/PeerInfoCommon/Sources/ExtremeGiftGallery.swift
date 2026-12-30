import UIKit
import AccountContext
import TelegramCore
import SwiftSignalKit

struct ExtremeGiftDraft {
    let id: UUID
    let giftId: Int64
    let title: String
    var number: Int32
    var pinned: Bool
    var art: ExtremeArtwork
    let existing: Bool

    init(gift: StarGift.Gift, number: Int32) {
        id = UUID()
        giftId = gift.id
        title = gift.title ?? "Gift \(gift.price) ★"
        self.number = number
        pinned = false
        art = ExtremeArtwork(gift: gift)
        existing = false
    }

    init?(unique: StarGift.UniqueGift) {
        guard let design = ExtremeArtwork(attributes: unique.attributes) else { return nil }
        id = UUID()
        giftId = unique.giftId
        title = unique.title
        number = unique.number
        pinned = false
        art = design
        existing = false
    }

    init?(item: ExtremeLocalProfile.Decoration) {
        guard let design = item.design else { return nil }
        id = item.id
        giftId = item.giftId
        title = item.title
        number = item.number
        pinned = item.pinned
        art = design
        existing = true
    }
}

final class ExtremeGiftCell: UICollectionViewCell {
    let artwork = ExtremeGiftView(frame: .zero)
    let caption = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(artwork)
        caption.font = .systemFont(ofSize: 13, weight: .medium)
        caption.textAlignment = .center
        caption.adjustsFontSizeToFitWidth = true
        caption.minimumScaleFactor = 0.75
        contentView.addSubview(caption)
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    required init?(coder: NSCoder) { return nil }
    override func layoutSubviews() {
        super.layoutSubviews()
        let side = contentView.bounds.width
        artwork.frame = CGRect(x: 0, y: 0, width: side, height: side)
        caption.frame = CGRect(x: 0, y: side, width: side, height: 24)
    }
}

class ExtremeGiftGrid: UICollectionViewController, UICollectionViewDelegateFlowLayout, UISearchResultsUpdating {
    let context: AccountContext
    let account: Int64
    let search = UISearchController(searchResultsController: nil)
    private let empty = UILabel()

    init(context: AccountContext) {
        self.context = context
        self.account = context.account.peerId.id._internalGetInt64Value()
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        super.init(collectionViewLayout: layout)
        navigationItem.backButtonDisplayMode = .minimal
    }
    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.register(ExtremeGiftCell.self, forCellWithReuseIdentifier: "gift")
        collectionView.backgroundColor = .systemGroupedBackground
        collectionView.keyboardDismissMode = .onDrag
        search.obscuresBackgroundDuringPresentation = false
        search.searchResultsUpdater = self
        search.searchBar.placeholder = "Поиск"
        navigationItem.searchController = search
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
        empty.numberOfLines = 0
        empty.textAlignment = .center
        empty.textColor = .secondaryLabel
        empty.font = .preferredFont(forTextStyle: .body)
        collectionView.backgroundView = empty
    }

    func display(emptyText: String?) {
        empty.text = emptyText
        empty.isHidden = emptyText == nil
        collectionView.reloadData()
    }
    var query: String { (search.searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
    func updateSearchResults(for searchController: UISearchController) { refresh() }
    func refresh() {}
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt path: IndexPath) -> CGSize {
        let width = collectionView.bounds.width - collectionView.adjustedContentInset.left - collectionView.adjustedContentInset.right - 24
        let columns = max(2, min(6, Int((width + 8) / 106)))
        let side = max(1, floor((width - CGFloat(columns - 1) * 8) / CGFloat(columns)))
        return CGSize(width: side, height: side + 24)
    }
}

final class ExtremeGiftGallery: ExtremeGiftGrid {
    private let tabs = UISegmentedControl(items: ["Витрина", "Каталог"])
    var promptOnOpen = false
    private let readOnly: Bool
    private var catalog: [StarGift.Gift] = []
    private var displayed: [ExtremeGiftDraft] = []
    private let subscription = MetaDisposable()
    private let lookup = MetaDisposable()
    private var showCatalog: Bool { !readOnly && tabs.selectedSegmentIndex == 1 }

    init(context: AccountContext, readOnly: Bool = false) {
        self.readOnly = readOnly
        super.init(context: context)
        tabs.selectedSegmentIndex = !readOnly && ExtremeLocalProfile.load(account).items.isEmpty ? 1 : 0
    }

    required init?(coder: NSCoder) { return nil }
    deinit { subscription.dispose(); lookup.dispose() }

    override func viewDidLoad() {
        super.viewDidLoad()
        if readOnly {
            title = "Подарки · EXTREME"
            navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(closeGallery))
            return
        }
        navigationItem.titleView = tabs
        tabs.addTarget(self, action: #selector(changeTab), for: .valueChanged)
        let link = UIBarButtonItem(image: UIImage(systemName: "link"), style: .plain, target: self, action: #selector(importLink))
        link.accessibilityLabel = "Добавить по ссылке t.me/nft"
        navigationItem.rightBarButtonItem = link
        subscription.set((context.engine.payments.cachedStarGifts() |> deliverOnMainQueue).start(next: { [weak self] gifts in
            guard let self else { return }
            self.catalog = (gifts ?? []).compactMap { gift in
                if case let .generic(item) = gift { return item }
                return nil
            }
            if self.showCatalog { self.refresh() }
        }))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if promptOnOpen && !readOnly {
            promptOnOpen = false
            importLink()
        }
    }

    @objc private func closeGallery() { dismiss(animated: true) }
    @objc private func changeTab() {
        search.searchBar.text = nil
        refresh()
        collectionView.setContentOffset(CGPoint(x: 0, y: -collectionView.adjustedContentInset.top), animated: false)
    }

    override func refresh() {
        let profile = ExtremeLocalProfile.load(account)
        let filter = query
        if showCatalog {
            var next: [Int64: Int32] = [:]
            for item in profile.items { next[item.giftId] = max(next[item.giftId] ?? 1, item.number < 999999999 ? item.number + 1 : 1) }
            displayed = catalog.map { ExtremeGiftDraft(gift: $0, number: next[$0.id] ?? 1) }
        } else {
            displayed = profile.ordered.compactMap { ExtremeGiftDraft(item: $0) }
        }
        if !filter.isEmpty {
            displayed = displayed.filter { "\($0.title) #\($0.number) \($0.art.model.extremeName) \($0.giftId)".localizedCaseInsensitiveContains(filter) }
        }
        let message = showCatalog ? "Каталог Telegram пока пуст.\nМожно добавить подарок по ссылке ↗" : "На витрине пока нет подарков."
        display(emptyText: displayed.isEmpty ? (filter.isEmpty ? message : "Ничего не найдено") : nil)
    }

    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { displayed.count }
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt path: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "gift", for: path)
        guard let tile = cell as? ExtremeGiftCell else { return cell }
        let item = displayed[path.item]
        tile.artwork.configure(context: context, art: item.art, number: showCatalog ? nil : item.number, pinned: item.pinned)
        tile.caption.text = item.title
        tile.accessibilityLabel = showCatalog ? item.title : "\(item.title) #\(item.number)"
        return tile
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt path: IndexPath) {
        guard displayed.indices.contains(path.item) else { return }
        select(displayed[path.item])
    }

    private func select(_ draft: ExtremeGiftDraft) {
        if navigationItem.prompt != nil {
            lookup.set(nil)
            finishLookup()
        }
        let editor = ExtremeGiftDesigner(context: context, draft: draft, readOnly: readOnly)
        editor.onSave = { [weak self] in
            self?.tabs.selectedSegmentIndex = 0
            self?.search.searchBar.text = nil
        }
        navigationController?.pushViewController(editor, animated: true)
    }

    @objc private func importLink() {
        extremeInput("Подарок по ссылке", help: "https://t.me/nft/Название-123 или название и номер через дефис. Будет загружено только оформление.", initial: "", keyboard: .URL) { [weak self] input in
            guard let self, self.viewIfLoaded?.window != nil else { return }
            guard let slug = ExtremeLocalProfile.slug(input) else { self.extremeNotice("Проверьте ссылку и номер подарка."); return }
            self.loadGift(slug)
        }
    }

    private func loadGift(_ slug: String) {
        navigationItem.prompt = "Загружаем оформление…"
        navigationItem.rightBarButtonItem?.isEnabled = false
        let signal = context.engine.payments.getUniqueStarGift(slug: slug)
        |> timeout(18.0, queue: .mainQueue(), alternate: .fail(.generic))
        |> deliverOnMainQueue
        lookup.set(signal.start(next: { [weak self] gift in
            guard let self else { return }
            self.finishLookup()
            guard self.navigationController?.topViewController === self, self.viewIfLoaded?.window != nil else { return }
            guard let draft = ExtremeGiftDraft(unique: gift) else { self.extremeNotice("В подарке нет доступной модели."); return }
            self.select(draft)
        }, error: { [weak self] error in
            guard let self else { return }
            self.finishLookup()
            guard self.navigationController?.topViewController === self, self.viewIfLoaded?.window != nil else { return }
            switch error {
            case .alreadyBurned: self.extremeNotice("Telegram сообщает, что этот подарок уничтожен.")
            case .invalidSlug: self.extremeNotice("Подарок не найден. Проверьте название и номер в ссылке.")
            case .generic: self.extremeNotice("Не удалось загрузить подарок. Проверьте подключение и повторите попытку.")
            }
        }))
    }

    private func finishLookup() {
        navigationItem.prompt = nil
        navigationItem.rightBarButtonItem?.isEnabled = true
    }
}
