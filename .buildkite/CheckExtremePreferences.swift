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
        precondition(ExtremeLocalProfile.parse("a,b,c,d", phones: false) == nil)
        precondition(ExtremeLocalProfile.parse("a/b", phones: false) == nil)
        precondition(ExtremeLocalProfile.parse(" +888 111, 222 ", phones: true) == ["+888 111", "+222"])
        precondition(ExtremeLocalProfile.parse("abc", phones: true) == nil)
        precondition(ExtremeLocalProfile.parse("", phones: true) == [])
        profile.gifts = [.moon, .prism, .crown]
        precondition(profile.visible)
        let bytes = try JSONEncoder().encode(profile)
        let decoded = try JSONDecoder().decode(ExtremeLocalProfile.self, from: bytes)
        precondition(decoded == profile)
    }
}
