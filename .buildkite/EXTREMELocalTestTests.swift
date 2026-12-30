import XCTest
import EXTREME

final class EXTREMELocalTestTests: XCTestCase {
    func testIndependentRuns() throws {
        for phrase in ["Привет, EXTREME!", "Test 🔁"] {
            var progress: [Int] = []
            let checks = try EXTREMELocalTest.run(text: phrase) { progress.append($0) }
            XCTAssertEqual(progress, [1, 2, 3, 4, 5])
            XCTAssertEqual(checks.count, 5)
            XCTAssertFalse(checks.joined().contains(phrase))
        }
    }

    func testSavedMessagesRoundTrip() throws {
        let phrase = "Привет! Как дела?"
        let wire = try EXTREMESavedTest.seal(phrase, accountID: 12345)
        XCTAssertFalse(wire.contains(phrase))
        XCTAssertTrue(EXTREMEClient.isProtectedText(wire))
        let registry = EXTREMEConversationRegistry.shared
        guard case let .decrypted(decoded) = registry.resolve(wire, accountID: 12345, peerNamespace: .user, peerID: 12345) else {
            return XCTFail("Saved message did not open")
        }
        XCTAssertEqual(decoded, phrase)
        for peer in [Int64(12346), 12347] {
            guard case .unavailable = registry.resolve(wire, accountID: 12345, peerNamespace: .user, peerID: peer) else {
                return XCTFail("Unexpected peer")
            }
        }
        XCTAssertThrowsError(try EXTREMESavedTest.seal("   ", accountID: 12345))
    }

    func testDeviceOnlyEnvelopes() throws {
        let registry = EXTREMEConversationRegistry.shared
        let phrase = "Привет! Test 123"
        for algorithm in EXTREMEEncryptionAlgorithm.allCases {
            for mode in [EXTREMEProtectedMode.encrypted, .encryptedAndCustomEncoded] {
                for peer in [Int64(12345), 23456] {
                    let wire = try EXTREMEDeviceTest.seal(phrase, accountID: 12345, peerID: peer, mode: mode, algorithm: algorithm)
                    XCTAssertTrue(EXTREMEClient.isProtectedText(wire))
                    XCTAssertFalse(wire.contains(phrase))
                    XCTAssertEqual(registry.resolve(wire, accountID: 12345, peerNamespace: .user, peerID: peer), .decrypted(phrase))
                    XCTAssertEqual(registry.resolve(wire, accountID: 12345, peerNamespace: .user, peerID: 67890), .unavailable)
                    XCTAssertEqual(registry.resolve(wire, accountID: 12345, peerNamespace: .channel, peerID: peer), .unavailable)
                    XCTAssertEqual(registry.resolve(wire, accountID: 99999, peerNamespace: .user, peerID: peer), .unavailable)
                    let invalid = String(wire.dropLast()) + "!"
                    XCTAssertEqual(registry.resolve(invalid, accountID: 12345, peerNamespace: .user, peerID: peer), .unavailable)
                }
            }
        }
        for value in ["  ", String(repeating: "я", count: 513)] {
            XCTAssertThrowsError(try EXTREMEDeviceTest.seal(value, accountID: 12345, peerID: 12345, mode: .encrypted, algorithm: .aes256GCM))
        }
    }

    func testInvalidInput() {
        XCTAssertThrowsError(try EXTREMELocalTest.run(text: "   "))
        XCTAssertThrowsError(try EXTREMELocalTest.run(text: String(repeating: "я", count: 49)))
    }
}
