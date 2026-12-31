import Foundation
import AccountContext
import TelegramCore

/// The preview has no invoice, transferable reference, or shared wallet state.
public final class LocalGiftPreview {
    public let tile: ProfileGiftsContext.State.StarGift
    public let isSelf: Bool
    public let amountText: String?
    public let sufficient: Bool
    private let item: ExtremeLocalProfile.Decoration
    private let cost: ExtremeLocalProfile.DemoCost?
    private let account: Int64
    private let recipient: Int64
    private var applied = false

    public static func active(context: AccountContext, peer: EnginePeer.Id) -> Bool {
        guard peer.namespace == Namespaces.Peer.CloudUser else { return false }
        return ExtremeLocalProfile.load(context.account.peerId.id._internalGetInt64Value()).demoBalancesEnabled
    }

    // The grid and the sheet must quote the same currency. Never convert balances.
    public static func preferGrams(_ gift: StarGift.UniqueGift, profile: ExtremeLocalProfile) -> Bool {
        guard gift.resellAmounts?.contains(where: { $0.currency == .ton && $0.amount.value > 0 }) == true else { return false }
        return gift.resellForTonOnly || profile.activeStars == nil || gift.resellAmounts?.contains(where: { $0.currency == .stars && $0.amount.value > 0 }) != true
    }

    public init?(gift: StarGift, context: AccountContext, peer: EnginePeer.Id) {
        let accountId = context.account.peerId.id._internalGetInt64Value()
        let profile = ExtremeLocalProfile.load(accountId)
        let draft: ExtremeGiftDraft
        let original: StarGift.UniqueGift?
        let quoted: ExtremeLocalProfile.DemoCost?
        switch gift {
        case let .generic(value):
            var regular = ExtremeGiftDraft(gift: value, number: 1)
            regular.ordinaryPrice = value.price
            draft = regular
            original = nil
            quoted = value.price > 0 ? .stars(value.price) : nil
        case let .unique(value):
            guard let design = ExtremeGiftDraft(unique: value) else { return nil }
            draft = design
            original = value
            let stars = value.resellAmounts?.first(where: { $0.currency == .stars })?.amount.value
            let gram = value.resellAmounts?.first(where: { $0.currency == .ton })?.amount.value
            if Self.preferGrams(value, profile: profile), let gram {
                quoted = .gram(gram)
            } else if !value.resellForTonOnly, let stars, stars > 0 {
                quoted = .stars(stars)
            } else {
                quoted = nil
            }
        }
        guard let data = try? JSONEncoder().encode(draft.art.attributes) else { return nil }
        let decoration = ExtremeLocalProfile.Decoration(
            id: draft.id, giftId: draft.giftId, title: draft.title, number: draft.number,
            pinned: false, artwork: data, sourceSlug: draft.sourceSlug, ordinaryPrice: draft.ordinaryPrice)
        guard let display = Self.tile(decoration, owner: context.account.peerId, original: original, showSourceOwner: true) else { return nil }
        tile = display
        item = decoration
        cost = quoted
        account = accountId
        recipient = peer.id._internalGetInt64Value()
        isSelf = peer == context.account.peerId
        switch quoted {
        case let .stars(amount):
            amountText = "⭐️ " + String(amount)
            sufficient = (profile.activeStars ?? 0) >= amount
        case let .gram(amount):
            amountText = "💎 " + ExtremeLocalProfile.gramText(amount) + " GRAM"
            sufficient = (profile.activeGram ?? 0) >= amount
        case nil:
            amountText = nil
            sufficient = false
        }
    }

    public func confirm() -> String? {
        guard !applied, let cost else { return "Демо недоступно" }
        var profile = ExtremeLocalProfile.load(account)
        var value = item
        value.receivedAt = Int32(clamping: Int64(Date().timeIntervalSince1970))
        do {
            try profile.addPreview(value, cost: cost, account: account, peer: recipient)
            applied = true
            profile.save(account)
            return nil
        } catch ExtremeLocalProfile.DemoError.insufficient {
            return "Недостаточно средств на демо-балансе."
        } catch ExtremeLocalProfile.ChangeError.duplicate {
            return "Этот экземпляр уже есть в коллекции."
        } catch {
            return "Не удалось добавить подарок. Проверьте свободное место на витрине."
        }
    }

    public static func tile(_ item: ExtremeLocalProfile.Decoration, owner: EnginePeer.Id, original: StarGift.UniqueGift?, showSourceOwner: Bool = false) -> ProfileGiftsContext.State.StarGift? {
        let gift: StarGift
        if let price = item.regularPrice {
            guard let model = item.displayAttributes?.first(where: {
                if case .model = $0 { return true }
                return false
            }), case let .model(_, file, _, _) = model else { return nil }
            gift = .generic(StarGift.Gift(
                id: item.giftId, title: item.regularName(file: file), file: file,
                price: price, convertStars: 0, availability: nil, soldOut: nil, flags: [],
                upgradeStars: nil, releasedBy: nil, perUserLimit: nil, lockedUntilDate: nil,
                auctionSlug: nil, auctionGiftsPerRound: nil, auctionStartDate: nil,
                upgradeVariantsCount: nil, background: nil))
        } else if let unique = presentation(item, ownerId: owner, original: original, showSourceOwner: showSourceOwner) {
            gift = .unique(unique)
        } else {
            return nil
        }
        return ProfileGiftsContext.State.StarGift(
                gift: gift, reference: nil, fromPeer: nil, date: item.receivedAt ?? 0, text: nil, entities: nil,
                nameHidden: true, savedToProfile: true, pinnedToTop: item.pinned,
                convertStars: nil, canUpgrade: false, canExportDate: nil, upgradeStars: nil, transferStars: nil,
                canTransferDate: nil, canResaleDate: nil, collectionIds: nil, prepaidUpgradeHash: nil,
                upgradeSeparate: false, dropOriginalDetailsStars: nil, number: item.regularPrice == nil ? item.number : nil,
                isRefunded: false, canCraftAt: nil
        )
    }

    private static func identity(_ attributes: [StarGift.UniqueGift.Attribute]) -> [String] {
        var ids: [String] = []
        for attribute in attributes {
            switch attribute {
            case let .model(_, file, _, _): ids.append("m\(file.fileId.id)")
            case let .pattern(_, file, _): ids.append("p\(file.fileId.id)")
            case let .backdrop(_, id, _, _, _, _, _): ids.append("b\(id)")
            case .originalInfo: break
            }
        }
        return ids.sorted()
    }

    private static func presentation(_ item: ExtremeLocalProfile.Decoration, ownerId: EnginePeer.Id, original: StarGift.UniqueGift?, showSourceOwner: Bool) -> StarGift.UniqueGift? {
        guard var art = item.displayAttributes else { return nil }
        var displayedOwner: StarGift.UniqueGift.Owner = .peerId(ownerId)
        if showSourceOwner {
            displayedOwner = original?.owner ?? .name("—")
            if case let .address(address) = displayedOwner { displayedOwner = .name(address) }
        }
        var availability = StarGift.UniqueGift.Availability(issued: 0, total: 0)
        var amount: Int64?
        var currency: String?
        if let source = original, source.giftId == item.giftId, source.number == item.number,
           identity(source.attributes) == identity(art) {
            availability = source.availability
            amount = source.valueAmount
            currency = source.valueCurrency
            art = source.attributes.filter { attribute in
                if case .originalInfo = attribute { return false }
                return true
            }
        }
        return StarGift.UniqueGift(
            id: 0, giftId: item.giftId, title: item.title, number: item.number,
            slug: "extreme:" + item.id.uuidString, owner: displayedOwner, attributes: art, availability: availability,
            giftAddress: nil, resellAmounts: nil, resellForTonOnly: false, releasedBy: nil,
            valueAmount: amount, valueCurrency: currency, valueUsdAmount: nil, flags: [],
            themePeerId: nil, peerColor: nil, hostPeerId: nil, minOfferStars: nil, craftChancePermille: nil
        )
    }
}
