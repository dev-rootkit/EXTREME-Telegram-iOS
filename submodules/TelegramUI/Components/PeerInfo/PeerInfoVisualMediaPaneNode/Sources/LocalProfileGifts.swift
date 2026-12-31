import Foundation
import UIKit
import Display
import AccountContext
import TelegramCore
import SwiftSignalKit
import LocalProfileVisuals
import GiftViewScreen

/// Display projections only. No local reference ever enters ProfileGiftsContext.
public enum LocalProfileGifts {
    private static func items(context: AccountContext, peerId: EnginePeer.Id) -> [ExtremeLocalProfile.Decoration] {
        guard peerId == context.account.peerId else { return [] }
        let profile = ExtremeLocalProfile.load(peerId.id._internalGetInt64Value())
        return profile.enabled ? profile.ordered : []
    }

    public static func hasItems(context: AccountContext, peerId: EnginePeer.Id) -> Bool {
        return items(context: context, peerId: peerId).contains { $0.displayAttributes != nil }
    }

    public static func tiles(context: AccountContext, peerId: EnginePeer.Id, limit: Int = ExtremeLocalProfile.maxItems) -> [ProfileGiftsContext.State.StarGift] {
        return entries(context: context, peerId: peerId, limit: limit).map { $0.tile }
    }

    struct Entry {
        let id: String
        let tile: ProfileGiftsContext.State.StarGift
    }

    static func entries(context: AccountContext, peerId: EnginePeer.Id, limit: Int = ExtremeLocalProfile.maxItems) -> [Entry] {
        var result: [Entry] = []
        for item in items(context: context, peerId: peerId) {
            if result.count >= limit { break }
            guard let tile = tile(item, owner: peerId, original: nil) else { continue }
            result.append(Entry(id: "extreme:" + item.id.uuidString, tile: tile))
        }
        return result
    }

    static func tile(_ item: ExtremeLocalProfile.Decoration, owner: EnginePeer.Id, original: StarGift.UniqueGift?) -> ProfileGiftsContext.State.StarGift? {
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
        } else if let unique = presentation(item, ownerId: owner, original: original) {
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

    private static func presentation(_ item: ExtremeLocalProfile.Decoration, ownerId: EnginePeer.Id, original: StarGift.UniqueGift?) -> StarGift.UniqueGift? {
        guard var art = item.displayAttributes else { return nil }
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
            slug: "extreme:" + item.id.uuidString, owner: .peerId(ownerId), attributes: art, availability: availability,
            giftAddress: nil, resellAmounts: nil, resellForTonOnly: false, releasedBy: nil,
            valueAmount: amount, valueCurrency: currency, valueUsdAmount: nil, flags: [],
            themePeerId: nil, peerColor: nil, hostPeerId: nil, minOfferStars: nil, craftChancePermille: nil
        )
    }
}

/// Both avatar layouts and the Gifts grid use Telegram's own detail sheet.
public final class LocalProfileGiftViewer {
    private let lookup = MetaDisposable()

    public init() {}

    deinit {
        lookup.dispose()
    }

    public func open(_ id: String, context: AccountContext, from controller: ViewController?) {
        lookup.set(nil)
        let account = context.account.peerId.id._internalGetInt64Value()
        let profile = ExtremeLocalProfile.load(account)
        guard let controller, profile.enabled,
              let item = profile.items.first(where: { "extreme:" + $0.id.uuidString == id }) else { return }
        let show: (StarGift.UniqueGift?) -> Void = { [weak controller] original in
            guard let controller, controller.isViewLoaded, controller.view.window != nil,
                  !controller.isBeingDismissed, !controller.isMovingFromParent else { return }
            let current = ExtremeLocalProfile.load(account)
            guard current.enabled, current.items.contains(item),
                  let tile = LocalProfileGifts.tile(item, owner: context.account.peerId, original: original) else { return }
            let subject: GiftViewScreen.Subject
            switch tile.gift {
            case let .unique(gift): subject = .uniqueGift(gift, nil)
            case .generic: subject = .profileGift(context.account.peerId, tile)
            }
            let screen = GiftViewScreen(context: context, subject: subject, customAction: .init(title: "OK", action: {}))
            screen.localDate = item.receivedAt
            screen.localSlug = item.lookupSlug
            screen.localMenu = { [weak screen] in
                guard let screen else { return }
                Self.showMenu(screen, account: account, id: item.id)
            }
            controller.push(screen)
        }
        guard let slug = item.lookupSlug else {
            show(nil)
            return
        }
        let signal = context.engine.payments.getUniqueStarGift(slug: slug)
        |> take(1)
        |> timeout(2.5, queue: .mainQueue(), alternate: .fail(.generic))
        |> deliverOnMainQueue
        lookup.set(signal.start(next: { show($0) }, error: { _ in show(nil) }))
    }

    private static func showMenu(_ screen: GiftViewScreen, account: Int64, id: UUID) {
        let profile = ExtremeLocalProfile.load(account)
        guard let item = profile.items.first(where: { $0.id == id }) else { return }
        let menu = UIAlertController(title: "Демо · Мой профиль", message: nil, preferredStyle: .actionSheet)
        func change(_ update: (inout ExtremeLocalProfile) throws -> Void) {
            var current = ExtremeLocalProfile.load(account)
            guard current.enabled, current.items.contains(item) else { screen.dismiss(); return }
            do {
                try update(&current)
                current.save(account)
                screen.dismiss()
            } catch {
                let error = UIAlertController(title: "Можно закрепить до шести подарков", message: nil, preferredStyle: .alert)
                error.addAction(UIAlertAction(title: "OK", style: .cancel))
                screen.present(error, animated: true)
            }
        }
        if item.regularPrice == nil {
            menu.addAction(UIAlertAction(title: profile.wornId == id ? "Take Off" : "Wear", style: .default) { _ in
                change { $0.wornId = $0.wornId == id ? nil : id }
            })
        }
        menu.addAction(UIAlertAction(title: item.pinned ? "Unpin" : "Pin", style: .default) { _ in
            change { try $0.togglePin(id) }
        })
        menu.addAction(UIAlertAction(title: "Delete Gift", style: .destructive) { _ in
            let alert = UIAlertController(title: "Удалить локальную копию?", message: "Оригинал останется без изменений.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
            alert.addAction(UIAlertAction(title: "Удалить", style: .destructive) { _ in
                change { $0.removeDecoration(id) }
            })
            screen.present(alert, animated: true)
        })
        menu.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        if let popover = menu.popoverPresentationController {
            popover.sourceView = screen.view
            popover.sourceRect = CGRect(x: screen.view.bounds.maxX - 40, y: screen.view.safeAreaInsets.top + 32, width: 1, height: 1)
        }
        screen.present(menu, animated: true)
    }
}
