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
        var result: [ProfileGiftsContext.State.StarGift] = []
        for item in items(context: context, peerId: peerId) {
            if result.count >= limit { break }
            guard let gift = presentation(item, original: nil) else { continue }
            result.append(ProfileGiftsContext.State.StarGift(
                gift: .unique(gift), reference: nil, fromPeer: nil, date: 0, text: nil, entities: nil,
                nameHidden: true, savedToProfile: true, pinnedToTop: item.pinned,
                convertStars: nil, canUpgrade: false, canExportDate: nil, upgradeStars: nil, transferStars: nil,
                canTransferDate: nil, canResaleDate: nil, collectionIds: nil, prepaidUpgradeHash: nil,
                upgradeSeparate: false, dropOriginalDetailsStars: nil, number: item.number,
                isRefunded: false, canCraftAt: nil
            ))
        }
        return result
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

    static func presentation(_ item: ExtremeLocalProfile.Decoration, original: StarGift.UniqueGift?) -> StarGift.UniqueGift? {
        guard var art = item.displayAttributes else { return nil }
        var owner: StarGift.UniqueGift.Owner = .name("—")
        var availability = StarGift.UniqueGift.Availability(issued: 0, total: 0)
        var amount: Int64?
        var currency: String?
        if let source = original, source.giftId == item.giftId, source.number == item.number,
           identity(source.attributes) == identity(art) {
            availability = source.availability
            amount = source.valueAmount
            currency = source.valueCurrency
            if let originalOwner = source.owner {
                if case let .address(address) = originalOwner {
                    owner = .name(address)
                } else {
                    owner = originalOwner
                }
            }
            art = source.attributes.filter { attribute in
                if case .originalInfo = attribute { return false }
                return true
            }
        }
        return StarGift.UniqueGift(
            id: 0, giftId: item.giftId, title: item.title, number: item.number,
            slug: "extreme:" + item.id.uuidString, owner: owner, attributes: art, availability: availability,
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
                  let gift = LocalProfileGifts.presentation(item, original: original) else { return }
            controller.push(GiftViewScreen(context: context, subject: .uniqueGift(gift, nil)))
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
}
