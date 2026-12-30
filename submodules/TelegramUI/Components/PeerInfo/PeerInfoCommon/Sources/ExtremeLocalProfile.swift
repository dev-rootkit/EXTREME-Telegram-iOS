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

    public init() {}

    public var visible: Bool {
        enabled && !(handles.isEmpty && numbers.isEmpty && gifts.isEmpty)
    }

    /// Parse display-only aliases. An empty field restores the Telegram row.
    public static func parse(_ input: String, phones: Bool) -> [String]? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        let parts = trimmed.components(separatedBy: ",")
        guard parts.count <= 3 else { return nil }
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
            guard !values.contains(where: { $0.lowercased() == value.lowercased() }) else { return nil }
            values.append(value)
        }
        return values
    }

    private static func key(_ account: Int64) -> String {
        "EXTREME.local-profile.v1.\(account)"
    }

    /// Each Telegram account has a separate local collection.
    public static func load(_ account: Int64) -> Self {
        guard account > 0, let data = UserDefaults.standard.data(forKey: key(account)),
              let value = try? JSONDecoder().decode(Self.self, from: data) else { return Self() }
        return value
    }

    public func save(_ account: Int64) {
        guard account > 0 else { return }
        if self == Self() {
            UserDefaults.standard.removeObject(forKey: Self.key(account))
        } else if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.key(account))
        }
    }
}
