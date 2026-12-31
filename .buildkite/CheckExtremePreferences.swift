import Foundation

@main
struct CheckExtremePreferences {
    static func main() throws {
        let user: Int64 = 12345
        let other: Int64 = 67890
        precondition(ExtremeTestMode.ticket(account: user, peer: user) == nil)
        ExtremeTestMode.select(.saved, account: user)
        let first = ExtremeTestMode.ticket(account: user, peer: user)
        precondition(first != nil)
        precondition(ExtremeTestMode.ticket(account: user, peer: other) == nil)
        ExtremeTestMode.select(.personal, account: user)
        precondition(first != ExtremeTestMode.ticket(account: user, peer: user))
        precondition(ExtremeTestMode.ticket(account: user, peer: other) != nil)
        precondition(ExtremeTestMode.ticket(account: other, peer: user) == nil)
        ExtremeTestMode.select(.disabled, account: user)
        precondition(ExtremeTestMode.ticket(account: user, peer: other) == nil)

        var profile = ExtremeLocalProfile()
        precondition(!profile.visible)
        profile.enabled = true
        precondition(!profile.visible)
        profile.handles = ExtremeLocalProfile.parse("@iris, orbit", phones: false) ?? []
        precondition(profile.handles == ["@iris", "@orbit"])
        precondition(ExtremeLocalProfile.parse("a,A", phones: false) == nil)
        precondition(ExtremeLocalProfile.parse("a,b,c,d", phones: false) == ["@a", "@b", "@c", "@d"])
        precondition(ExtremeLocalProfile.parse("a,b,c,d,e,f,g,h,i,j", phones: false)?.count == 10)
        precondition(ExtremeLocalProfile.parse("a,b,c,d,e,f,g,h,i,j,k", phones: false) == nil)
        precondition(ExtremeLocalProfile.parse("111,222,333", phones: true) == ["+111", "+222", "+333"])
        precondition(ExtremeLocalProfile.parse("111,222,333,444", phones: true) == nil)
        precondition(ExtremeLocalProfile.parse("a/b", phones: false) == nil)
        precondition(ExtremeLocalProfile.parse(" +888 111, 222 ", phones: true) == ["+888 111", "+222"])
        precondition(ExtremeLocalProfile.parse("abc", phones: true) == nil)
        precondition(ExtremeLocalProfile.parse("", phones: true) == [])
        profile.gifts = [.moon, .prism, .crown]
        precondition(profile.visible)
        let bytes = try JSONEncoder().encode(profile)
        let decoded = try JSONDecoder().decode(ExtremeLocalProfile.self, from: bytes)
        precondition(decoded == profile)

        let legacy = Data(#"{"enabled":true,"handles":["@legacy"],"numbers":[],"gifts":["moon"],"edition":4}"#.utf8)
        var local = try JSONDecoder().decode(ExtremeLocalProfile.self, from: legacy)
        precondition(local.items.isEmpty && local.activeLevel == nil && local.handles == ["@legacy"])
        precondition(ExtremeLocalProfile.slug(" https://t.me/nft/SwissWatch-8958 ") == "SwissWatch-8958")
        for invalid in ["https://example.com/nft/a-1", "https://t.me/nft/A-2/3", "a-0", "a-+1", "", "a--2", "a-2?query"] {
            precondition(ExtremeLocalProfile.slug(invalid) == nil)
        }
        precondition(ExtremeLocalProfile.anonymousNumber("+888 1234 5678") == "+888 1234 5678")
        precondition(ExtremeLocalProfile.anonymousNumber("00001111") == "+888 0000 1111")
        precondition(ExtremeLocalProfile.anonymousNumber("12345") == nil)
        precondition(ExtremeLocalProfile.parse("+888 123, +888123", phones: true) == nil)
        precondition(ExtremeLocalProfile.nano("0,000000001") == 1)
        precondition(ExtremeLocalProfile.nano("15.25") == 15250000000)
        precondition(ExtremeLocalProfile.nano("9223372036.854775807") == Int64.max)
        for invalid in ["-1", "1.1234567890", "Infinity", "", "1.0.0", "9223372036.854775808"] {
            precondition(ExtremeLocalProfile.nano(invalid) == nil)
        }
        precondition(ExtremeLocalProfile.parseProgress(" 0 / 100 ") == "0/100")
        precondition(ExtremeLocalProfile.parseProgress("10/10") == "10/10")
        for invalid in ["1/0", "11/10", "0/-1", "1/2/3", "a/b", "0.5/1"] {
            precondition(ExtremeLocalProfile.parseProgress(invalid) == nil)
        }
        for level in 0...100 {
            local.level = level
            precondition(local.activeLevel == ((1...99).contains(level) ? level : nil))
        }
        local.level = 99
        local.gram = "17.5"
        local.progress = "1/10"
        local.prices = ["@legacy": "25", "@unused": "1"]
        local.removeUnusedPrices()
        precondition(local.prices == ["@legacy": "25"])
        local.stars = "999999999999"
        precondition(local.activeStars == 999999999999)
        for value in ["", "-1", "3.2", "9999999999999", " 12"] {
            local.stars = value
            precondition(local.activeStars == nil)
        }
        local.stars = "0"
        precondition(local.activeStars == 0)
        local.enabled = false
        precondition(local.activeStars == nil)
        precondition(!local.visible && local.activeGram == nil && local.activeLevel == nil)
        func sample(_ number: Int32, pinned: Bool) -> ExtremeLocalProfile.Decoration {
            ExtremeLocalProfile.Decoration(id: UUID(), giftId: 7, title: "Test", number: number, pinned: pinned, artwork: Data([1]), receivedAt: 123)
        }
        var imported = sample(1, pinned: false)
        let oldData = try JSONEncoder().encode(imported)
        let legacyGift = try JSONDecoder().decode(ExtremeLocalProfile.Decoration.self, from: oldData)
        precondition(legacyGift.lookupSlug == "Test-1")
        imported.sourceSlug = "SwissWatch-1"
        precondition(imported.lookupSlug == "SwissWatch-1")
        imported.number = 2
        precondition(imported.lookupSlug == nil)
        imported.number = 1
        try local.put(imported)
        for number in 2...7 { try local.put(sample(Int32(number), pinned: true)) }
        precondition(local.ordered.first?.number == 2 && local.ordered.last?.number == 1)
        do {
            try local.put(sample(8, pinned: true))
            preconditionFailure("pin limit")
        } catch ExtremeLocalProfile.ChangeError.pins {}
        do {
            try local.put(sample(1, pinned: false))
            preconditionFailure("duplicate edition")
        } catch ExtremeLocalProfile.ChangeError.duplicate {}
        var replacement = local.items[0]
        replacement.number = 100
        try local.put(replacement)
        precondition(local.items.count == 7 && local.items[0].number == 100)
        var demo = ExtremeLocalProfile()
        demo.enabled = true
        demo.stars = "100"
        demo.gram = "2.000000001"
        let ordinary = ExtremeLocalProfile.Decoration(id: UUID(), giftId: 7, title: "Gift 15 ★", number: 1, pinned: false, artwork: Data([1]), receivedAt: 200)
        precondition(ordinary.regularPrice == 15 && ordinary.lookupSlug == nil)
        try demo.addPreview(ordinary, cost: .stars(15), account: user, peer: user)
        precondition(demo.activeStars == 85 && demo.activeGram == 2_000_000_001)
        var earlier = sample(1, pinned: false)
        earlier.receivedAt = 100
        try demo.addPreview(earlier, cost: .gram(1), account: user, peer: user)
        precondition(demo.gram == "2" && demo.activeStars == 85)
        let sameDate = ExtremeLocalProfile.Decoration(id: UUID(), giftId: 7, title: "Bear", number: 1, pinned: false, artwork: Data([1]), receivedAt: 100, ordinaryPrice: 15)
        try demo.addPreview(sameDate, cost: .gram(1_999_999_999), account: user, peer: user)
        precondition(demo.activeGram == 1 && demo.gram == "0.000000001")
        precondition(demo.ordered.map { $0.id } == [earlier.id, sameDate.id, ordinary.id])
        try demo.togglePin(ordinary.id)
        precondition(demo.ordered.first?.id == ordinary.id)
        try demo.togglePin(ordinary.id)
        precondition(demo.ordered.last?.id == ordinary.id)
        precondition(demo.cards(for: user).count == 3 && demo.cards(for: other).isEmpty)
        let snapshot = demo
        do {
            try demo.addPreview(sample(1, pinned: false), cost: .stars(1), account: user, peer: user)
            preconditionFailure("duplicate charged")
        } catch ExtremeLocalProfile.ChangeError.duplicate {}
        for cost in [ExtremeLocalProfile.DemoCost.stars(86), .gram(2), .gram(0), .stars(-1)] {
            do {
                try demo.addPreview(sample(2, pinned: false), cost: cost, account: user, peer: user)
                preconditionFailure("invalid cost accepted")
            } catch ExtremeLocalProfile.DemoError.insufficient {}
        }
        precondition(demo == snapshot)
        demo.wornId = earlier.id
        demo.handles = ["@iris"]
        demo.aliasDates = ["@iris": 123, "@old": 456]
        demo.removeUnusedPrices()
        precondition(demo.aliasDates == ["@iris": 123])
        let roundTrip = try JSONDecoder().decode(ExtremeLocalProfile.self, from: JSONEncoder().encode(demo))
        precondition(roundTrip == demo)
        demo.removeDecoration(earlier.id)
        precondition(demo.wornId == nil && demo.items.count == 2)

        var outbound = sample(10, pinned: false)
        outbound.receivedAt = 321
        try demo.addPreview(outbound, cost: .stars(15), account: user, peer: other)
        precondition(demo.activeStars == 70 && demo.items.count == 2 && demo.cards(for: other).first?.gift == outbound)
        let afterSend = demo
        do {
            try demo.addPreview(outbound, cost: .stars(15), account: user, peer: other)
            preconditionFailure("charged for the same action twice")
        } catch ExtremeLocalProfile.ChangeError.duplicate {}
        precondition(demo == afterSend)
        for input in ["", "-1", "0", "0.0000000001", "1.5.0", "9223372037"] {
            do {
                try demo.simulateGram(input, peer: other, date: 322)
                preconditionFailure("invalid GRAM amount")
            } catch {}
            precondition(demo == afterSend)
        }
        try demo.simulateGram("0.000000001", peer: other, date: 322)
        precondition(demo.activeGram == 0 && demo.cards(for: other).first?.grams == "0.000000001")
        let afterGram = demo
        do {
            try demo.simulateGram("1", peer: other, date: 323)
            preconditionFailure("overspend")
        } catch ExtremeLocalProfile.DemoError.insufficient {}
        precondition(demo == afterGram)
        try demo.simulateGiftTransfer(ordinary.id, peer: other, date: 324)
        precondition(demo.items.count == 1 && demo.cards(for: user).count == 1)
        precondition(demo.cards(for: other).first?.gift?.id == ordinary.id && demo.activeStars == 70)
        demo.hideCards(for: other)
        precondition(demo.cards(for: other).isEmpty && demo.cards(for: user).count == 1)
        var archive = demo
        archive.gram = "1"
        for stamp in 1...31 {
            try archive.simulateGram("0,001", peer: other, date: Int32(stamp))
        }
        let history = archive.cards(for: other)
        precondition(history.count == 30 && history.first?.date == 31 && history.last?.date == 2)
        precondition(archive.activeGram == 969_000_000)
        let restored = try JSONDecoder().decode(ExtremeLocalProfile.self, from: JSONEncoder().encode(archive))
        precondition(restored.cards(for: other) == history)
        local.save(user)
        defer { ExtremeLocalProfile().save(user) }
        precondition(ExtremeLocalProfile.load(user) == local && !ExtremeLocalProfile.load(other).visible)
        ExtremeLocalProfile().save(user)
        precondition(!ExtremeLocalProfile.load(user).visible)
    }
}
