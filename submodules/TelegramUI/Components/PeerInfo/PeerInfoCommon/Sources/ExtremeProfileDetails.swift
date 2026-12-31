import Foundation
import Display
import AccountContext
import CollectibleItemInfoScreen
import TelegramCore
import TelegramPresentationData

extension ExtremeLocalProfile {
    public struct DisplayRow {
        public let id: String
        public let label: String
        public let value: String
        let price: Int64?
        let date: Int32?

        public func screen(context: AccountContext, peer: EnginePeer?) -> ViewController {
            return CollectibleItemInfoScreen(context: context, localValue: value, price: price, date: date, peer: peer)
        }
    }

    /// Only the profile header and its read-only level sheet use this projection.
    public func displayRating(base: TelegramStarRating?) -> TelegramStarRating? {
        guard enabled else { return nil }
        let points = progress.flatMap(Self.parseProgress)?.split(separator: "/").compactMap { Int64(String($0)) }
        guard activeLevel != nil || points?.count == 2 else { return nil }
        let level = Int32(activeLevel ?? max(1, Int(base?.level ?? 1)))
        if let points, points.count == 2 {
            return TelegramStarRating(level: level, currentLevelStars: 0, stars: points[0], nextLevelStars: points[1])
        }
        let rating = base.flatMap { $0.level >= 0 ? $0 : nil }
        return TelegramStarRating(level: level, currentLevelStars: rating?.currentLevelStars ?? 0,
                                  stars: rating?.stars ?? 0, nextLevelStars: rating?.nextLevelStars)
    }

    public func displayRows(strings: PresentationStrings) -> [DisplayRow] {
        guard enabled else { return [] }
        var result: [DisplayRow] = []
        for (index, value) in (numbers + handles).enumerated() {
            let phone = value.hasPrefix("+")
            let label = phone ? (value.hasPrefix("+888") ? strings.UserInfo_AnonymousNumberLabel : strings.ContactInfo_PhoneLabelMobile) : strings.Profile_Username
            let price = (prices?[Self.priceKey(value)]).flatMap(Self.nano)
            result.append(DisplayRow(id: "extreme.alias.\(index)", label: label, value: value, price: price, date: aliasDates?[Self.priceKey(value)]))
        }
        return result
    }
}
