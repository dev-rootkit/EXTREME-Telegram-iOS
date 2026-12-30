import Foundation

/// Session-only opt-in. Changing the scope invalidates all previously armed composers.
enum ExtremeTestMode {
    enum Scope: CaseIterable {
        case disabled, saved, personal
    }

    struct Ticket: Equatable {
        let account: Int64
        let peer: Int64
        let session: UUID
    }

    // Accessed only from the main-thread menu and composer.
    private static var sessions: [Int64: (Scope, UUID)] = [:]

    static func scope(_ account: Int64) -> Scope {
        return sessions[account]?.0 ?? .disabled
    }

    static func select(_ scope: Scope, account: Int64) {
        if scope == .disabled {
            sessions.removeValue(forKey: account)
        } else {
            sessions[account] = (scope, UUID())
        }
    }

    static func ticket(account: Int64, peer: Int64) -> Ticket? {
        guard account > 0, peer > 0, let (scope, session) = sessions[account],
              scope == .personal || (scope == .saved && peer == account) else { return nil }
        return Ticket(account: account, peer: peer, session: session)
    }
}
