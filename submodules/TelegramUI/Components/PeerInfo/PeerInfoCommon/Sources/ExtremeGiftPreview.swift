import UIKit
import AccountContext
import TelegramCore

/// This branch only handles the current account's local display collection.
public enum LocalGiftPreview {
    public static func present(_ gift: StarGift, context: AccountContext, from controller: UIViewController, updated: @escaping () -> Void) -> Bool {
        let account = context.account.peerId.id._internalGetInt64Value()
        let profile = ExtremeLocalProfile.load(account)
        guard profile.activeStars != nil || profile.activeGram != nil else { return false }
        let draft: ExtremeGiftDraft
        let stars: Int64?
        switch gift {
        case let .generic(value):
            let numbers = Set(profile.items.filter { $0.giftId == value.id }.map { $0.number })
            let number = (1...Int32(ExtremeLocalProfile.maxItems + 1)).first { !numbers.contains($0) } ?? 1
            draft = ExtremeGiftDraft(gift: value, number: number)
            stars = value.price
        case let .unique(value):
            guard let design = ExtremeGiftDraft(unique: value) else {
                let error = UIAlertController(title: "Демо", message: "Модель подарка недоступна.", preferredStyle: .alert)
                error.addAction(UIAlertAction(title: "OK", style: .cancel))
                controller.present(error, animated: true)
                return true
            }
            draft = design
            stars = value.resellAmounts?.first(where: { $0.currency == .stars })?.amount.value
        }

        let prompt = UIAlertController(title: "Демо · " + draft.title,
            message: "Только для моего профиля. Реального платежа и отправки не будет.", preferredStyle: .alert)
        func selectDate(_ cost: ExtremeLocalProfile.DemoCost) {
            let picker = ExtremeDatePicker(kind: draft.ordinaryPrice == nil ? .collectible : .gift, current: nil) { [weak controller] date in
                guard let controller else { return }
                var current = ExtremeLocalProfile.load(account)
                let message: String
                do {
                    let data = try JSONEncoder().encode(draft.art.attributes)
                    let item = ExtremeLocalProfile.Decoration(id: draft.id, giftId: draft.giftId,
                        title: draft.title, number: draft.number, pinned: false, artwork: data,
                        sourceSlug: draft.sourceSlug, receivedAt: date, ordinaryPrice: draft.ordinaryPrice)
                    guard item.design != nil else { throw ExtremeLocalProfile.ChangeError.invalid }
                    try current.addPreview(item, cost: cost)
                    current.save(account)
                    updated()
                    message = "Подарок добавлен в мой профиль на этом устройстве."
                } catch ExtremeLocalProfile.DemoError.insufficient {
                    message = "Недостаточно средств на демо-балансе."
                } catch ExtremeLocalProfile.ChangeError.duplicate {
                    message = "Этот экземпляр уже есть в коллекции."
                } catch ExtremeLocalProfile.ChangeError.full {
                    message = "Витрина заполнена. Уберите один из подарков."
                } catch {
                    message = "Не удалось сохранить подарок."
                }
                let result = UIAlertController(title: "Демо", message: message, preferredStyle: .alert)
                result.addAction(UIAlertAction(title: "OK", style: .cancel))
                controller.present(result, animated: true)
            }
            let navigation = UINavigationController(rootViewController: picker)
            if let transition = controller.presentedViewController?.transitionCoordinator,
               transition.animate(alongsideTransition: nil, completion: { _ in
                   controller.present(navigation, animated: true)
               }) { return }
            controller.present(navigation, animated: true)
        }

        if let stars, stars > 0, let balance = profile.activeStars {
            let action = UIAlertAction(title: "\(stars) ★ · доступно \(balance)", style: .default) { _ in
                selectDate(.stars(stars))
            }
            action.isEnabled = balance >= stars
            prompt.addAction(action)
        }
        if profile.activeGram != nil, let gram = profile.gram {
            prompt.addTextField { field in
                field.keyboardType = .decimalPad
                field.placeholder = "Демо-цена в GRAM"
            }
            let action = UIAlertAction(title: "GRAM · доступно " + gram, style: .default) { [weak prompt] _ in
                guard let amount = ExtremeLocalProfile.nano(prompt?.textFields?.first?.text ?? ""), amount > 0 else { return }
                selectDate(.gram(amount))
            }
            action.isEnabled = false
            prompt.textFields?.first?.addAction(UIAction { [weak prompt, weak action] _ in
                let amount = ExtremeLocalProfile.nano(prompt?.textFields?.first?.text ?? "") ?? 0
                action?.isEnabled = amount > 0 && amount <= (profile.activeGram ?? 0)
            }, for: .editingChanged)
            prompt.addAction(action)
        }
        if prompt.actions.isEmpty { prompt.message = "Нет доступной демо-цены. Проверьте баланс в Visuals." }
        prompt.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        controller.present(prompt, animated: true)
        return true
    }
}
