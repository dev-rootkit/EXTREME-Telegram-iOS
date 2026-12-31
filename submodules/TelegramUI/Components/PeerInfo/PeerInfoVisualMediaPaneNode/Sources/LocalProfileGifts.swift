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
            guard let tile = LocalGiftPreview.tile(item, owner: peerId, original: nil) else { continue }
            result.append(Entry(id: "extreme:" + item.id.uuidString, tile: tile))
        }
        return result
    }

}

/// Both avatar layouts and the Gifts grid use Telegram's own detail sheet.
public final class LocalProfileGiftViewer {
    private let lookup = MetaDisposable()

    public init() {}

    deinit {
        lookup.dispose()
    }

    public func openCard(_ card: ExtremeLocalProfile.DemoCard, context: AccountContext, peer: EnginePeer.Id, from controller: ViewController?) {
        let account = context.account.peerId.id._internalGetInt64Value()
        guard let controller, let item = card.gift,
              ExtremeLocalProfile.load(account).cards(for: peer.id._internalGetInt64Value()).contains(card) else { return }
        if peer == context.account.peerId {
            open("extreme:" + item.id.uuidString, context: context, from: controller)
            return
        }
        lookup.set(nil)
        guard let tile = LocalGiftPreview.tile(item, owner: peer, original: nil) else { return }
        let subject: GiftViewScreen.Subject
        switch tile.gift {
        case let .unique(gift): subject = .uniqueGift(gift, nil)
        case .generic: subject = .profileGift(context.account.peerId, tile)
        }
        let screen = GiftViewScreen(context: context, subject: subject, customAction: .init(title: "OK", action: {}))
        screen.localCard = true
        screen.localDate = card.date
        controller.push(screen)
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
                  let tile = LocalGiftPreview.tile(item, owner: context.account.peerId, original: original) else { return }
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
