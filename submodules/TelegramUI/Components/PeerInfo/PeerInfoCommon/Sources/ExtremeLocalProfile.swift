import Foundation

/// Local decorations for My Profile only. Never used to construct an EnginePeer or an edit request.
public struct ExtremeLocalProfile: Codable, Equatable {
    public enum Gift: String, Codable, CaseIterable {
        case crown, orbit, prism, flame, moon, bolt

        public var name: String {
            switch self {
            case .crown: return "Royale"
            case .orbit: return "Orbit"
            case .prism: return "Prism"
            case .flame: return "Ember"
            case .moon: return "Eclipse"
            case .bolt: return "Pulse"
            }
        }

        public var symbol: String {
            switch self {
            case .crown: return "crown.fill"
            case .orbit: return "globe"
            case .prism: return "diamond.fill"
            case .flame: return "flame.fill"
            case .moon: return "moon.stars.fill"
            case .bolt: return "bolt.fill"
            }
        }
    }

    public var enabled = false
    public var handles: [String] = []
    public var numbers: [String] = []
    public var gifts: [Gift] = []
    public var edition = 1

    // Optional additions keep installations with the original v1 preferences readable.
    public var progress: String?
    public var gram: String?
    public var stars: String?
    public var prices: [String: String]?
    public var gradients: Bool?
    public var particles: Bool?
    public var glow: Bool?
    public var motion: Bool?
    public var level: Int?

    public static let changed = Notification.Name("EXTREME.localVisualsChanged")

    public var activeStars: Int64? {
        guard enabled, let stars, (1...12).contains(stars.count),
              stars.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return Int64(stars)
    }

    public var activeGram: Int64? {
        guard enabled, let gram else { return nil }
        return Self.nano(gram)
    }
    static func nano(_ text: String) -> Int64? {
        let parts = text.replacingOccurrences(of: ",", with: ".").components(separatedBy: ".")
        guard (1...2).contains(parts.count), parts[0].count <= 10,
              parts.allSatisfy({ !$0.isEmpty && $0.allSatisfy { $0.isASCII && $0.isNumber } }) else { return nil }
        let decimals = parts.count == 2 ? parts[1] : ""
        guard decimals.count <= 9 else { return nil }
        return Int64(parts[0] + decimals + String(repeating: "0", count: 9 - decimals.count))
    }
    static func parseProgress(_ input: String) -> String? {
        let parts = input.components(separatedBy: "/").map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count == 2, parts.allSatisfy({ (1...12).contains($0.count) && $0.allSatisfy { $0.isASCII && $0.isNumber } }),
              let done = Int64(parts[0]), let target = Int64(parts[1]), target > 0, done <= target else { return nil }
        return "\(done)/\(target)"
    }
    static func priceKey(_ value: String) -> String {
        value.hasPrefix("+") ? "+" + value.filter(\.isNumber) : value.lowercased()
    }
    mutating func removeUnusedPrices() {
        let keys = Set((handles + numbers).map(Self.priceKey))
        prices = prices?.filter { keys.contains($0.key) }
    }

    public var collection: [Decoration]?

    public struct Decoration: Equatable, Codable {
        public let id: UUID
        public let giftId: Int64
        public let title: String
        public var number: Int32
        public var pinned: Bool
        // Model, backdrop and pattern only. No owner, reference, message or payment data.
        let artwork: Data
        var sourceSlug: String? = nil

        public var lookupSlug: String? {
            // Build 10 saved only the display name.
            let fallback = title.filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
            guard let slug = ExtremeLocalProfile.slug(sourceSlug ?? "\(fallback)-\(number)"),
                  slug.hasSuffix("-\(number)") else { return nil }
            return slug
        }
    }

    public static let maxHandles = 10
    public static let maxItems = 60
    public static let maxPins = 6
    public static let levels = 1...99
    public var activeLevel: Int? {
        guard enabled, let level, Self.levels.contains(level) else { return nil }
        return level
    }

    public var items: [Decoration] { collection ?? [] }
    public var ordered: [Decoration] {
        items.filter { $0.pinned } + items.filter { !$0.pinned }
    }

    enum ChangeError: Error { case full, duplicate, pins, invalid }

    mutating func put(_ item: Decoration) throws {
        guard item.number > 0, item.number <= 999999999, !item.artwork.isEmpty,
              item.artwork.count <= 65536 else { throw ChangeError.invalid }
        var values = items
        if let index = values.firstIndex(where: { $0.id == item.id }) {
            values[index] = item
        } else {
            guard values.count < Self.maxItems else { throw ChangeError.full }
            values.append(item)
        }
        guard !values.contains(where: { $0.id != item.id && $0.giftId == item.giftId && $0.number == item.number }) else {
            throw ChangeError.duplicate
        }
        guard values.filter({ $0.pinned }).count <= Self.maxPins else { throw ChangeError.pins }
        guard values.reduce(0, { $0 + $1.artwork.count }) <= 512 * 1024 else { throw ChangeError.full }
        collection = values
        enabled = true
    }

    static func slug(_ input: String) -> String? {
        var value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        for prefix in ["https://t.me/nft/", "t.me/nft/"] where value.lowercased().hasPrefix(prefix) {
            value.removeFirst(prefix.count)
            break
        }
        let parts = value.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 2, (1...80).contains(parts[0].count),
              parts[0].allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }),
              (1...9).contains(parts[1].count), parts[1].allSatisfy({ $0.isASCII && $0.isNumber }),
              let number = Int32(parts[1]), number > 0 else { return nil }
        return value
    }

    static func anonymousNumber(_ input: String) -> String? {
        let cleaned = input.trimmingCharacters(in: .whitespaces)
        let raw = cleaned.first == "+" ? String(cleaned.dropFirst()) : cleaned
        guard raw.count <= 23, raw.allSatisfy({ "0123456789 -()".contains($0) }) else { return nil }
        var digits = raw.filter { $0.isNumber }
        if digits.count == 11 && digits.hasPrefix("888") { digits.removeFirst(3) }
        guard digits.count == 8 else { return nil }
        return "+888 \(digits.prefix(4)) \(digits.suffix(4))"
    }

    public init() {}

    public var visible: Bool {
        enabled && !(handles.isEmpty && numbers.isEmpty && gifts.isEmpty && items.isEmpty && activeLevel == nil && progress == nil && activeGram == nil && stars == nil)
    }

    /// Parse display-only aliases. An empty field restores the Telegram row.
    public static func parse(_ input: String, phones: Bool) -> [String]? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        let parts = trimmed.components(separatedBy: ",")
        guard parts.count <= (phones ? 3 : Self.maxHandles) else { return nil }
        var values: [String] = []
        for raw in parts {
            var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if phones {
                if value.first == "+" { value.removeFirst() }
                guard value.count <= 23, value.allSatisfy({ "0123456789 -()".contains($0) }),
                      (3...15).contains(value.filter({ $0.isNumber }).count) else { return nil }
                value = "+" + value
            } else {
                if value.first == "@" { value.removeFirst() }
                guard (1...32).contains(value.count),
                      value.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") }) else { return nil }
                value = "@" + value
            }
            guard !values.contains(where: { priceKey($0) == priceKey(value) }) else { return nil }
            values.append(value)
        }
        return values
    }

    private static func key(_ account: Int64) -> String {
        "EXTREME.local-profile.v1.\(account)"
    }

    private final class Entry: NSObject {
        let value: ExtremeLocalProfile
        init(_ value: ExtremeLocalProfile) { self.value = value }
    }
    private static let cache = NSCache<NSNumber, Entry>()

    /// Each Telegram account has a separate local collection.
    public static func load(_ account: Int64) -> Self {
        if Thread.isMainThread, let cached = Self.cache.object(forKey: NSNumber(value: account)) { return cached.value }
        guard account > 0, let data = UserDefaults.standard.data(forKey: key(account)),
              let value = try? JSONDecoder().decode(Self.self, from: data) else { return Self() }
        if Thread.isMainThread { Self.cache.setObject(Entry(value), forKey: NSNumber(value: account)) }
        return value
    }

    public func save(_ account: Int64) {
        guard account > 0 else { return }
        defer { NotificationCenter.default.post(name: Self.changed, object: NSNumber(value: account)) }
        Self.cache.removeObject(forKey: NSNumber(value: account))
        if self == Self() {
            UserDefaults.standard.removeObject(forKey: Self.key(account))
        } else if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.key(account))
        }
    }
}
