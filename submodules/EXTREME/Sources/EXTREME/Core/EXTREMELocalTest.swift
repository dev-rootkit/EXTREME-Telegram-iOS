import Foundation
import Security

/// One local exchange. Neither participant is registered with a Telegram chat.
public enum EXTREMELocalTest {
    enum Participant: String, CaseIterable {
        case a, b

        var service: String { "com.devrootkit.extreme.local-test.v1." + rawValue }
        var algorithm: EXTREMEEncryptionAlgorithm {
            self == .a ? .chaCha20Poly1305 : .aes256GCM
        }

        func file(_ name: String) -> URL {
            EXTREMELocalTest.directory.appendingPathComponent(rawValue + "-" + name + ".json")
        }
    }

    private static let lock = NSLock()
    private static let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("EXTREME-LocalTest-v1", isDirectory: true)

    private static func clean() throws {
        var failed = false
        for participant in Participant.allCases {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: participant.service
            ]
            let status = SecItemDelete(query as CFDictionary)
            if status != errSecSuccess && status != errSecItemNotFound { failed = true }
        }
        if FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.removeItem(at: directory)
        }
        if failed { throw EXTREMEClientError.persistenceUnavailable }
    }

    public struct Failure: Error {
        public let stage: String
    }

    /// Returns only successful checks. No transport payloads or keys leave the test.
    public static func run(text: String, progress: (Int) -> Void = { _ in }) throws -> [String] {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              text.utf8.count <= 96 else { throw Failure(stage: "Введите короткую фразу до 96 байт") }
        lock.lock()
        defer { lock.unlock() }
        var stage = "Очистка тестового хранилища"
        var checks: [String] = []
        do {
            // Recover from termination during an earlier run.
            try clean()
            stage = "Создание двух локальных участников"
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let a = try EXTREMEClient(localTest: .a)
            let b = try EXTREMEClient(localTest: .b)
            stage = "Приглашение и ответ"
            let invite = try a.createPairingInvitation(accountID: 1, peerNamespace: .user, peerID: 2)
            let reply = try b.createPairingResponse(to: invite.payload, accountID: 2, peerNamespace: .user, peerID: 1)
            let id = invite.pairingID
            guard id == reply.pairingID else { throw Failure(stage: stage) }
            let first = try a.completeInitiatedPairing(pairingID: id, responsePayload: reply.payload)
            let second = try b.completeAcceptedPairing(pairingID: id)
            checks.append("Сопряжение A ↔ B")
            progress(checks.count)

            stage = "Сверка отпечатков"
            guard first.pairingID == id, second.pairingID == id,
                  !first.fingerprint.isEmpty, first.fingerprint == second.fingerprint else {
                throw Failure(stage: stage)
            }
            try a.verifyPairing(pairingID: id, accountID: 1, peerNamespace: .user, peerID: 2, fingerprint: second.fingerprint)
            try b.verifyPairing(pairingID: id, accountID: 2, peerNamespace: .user, peerID: 1, fingerprint: first.fingerprint)
            let left = try a.openConversation(pairingID: id, accountID: 1, peerNamespace: .user, peerID: 2)
            let right = try b.openConversation(pairingID: id, accountID: 2, peerNamespace: .user, peerID: 1)
            checks.append("Отпечатки совпали")
            progress(checks.count)

            let modes: [(String, EXTREMEOutgoingTextMode)] = [
                ("CE", .customEncoding), ("E", .encrypted), ("E+CE", .encryptedAndCustomEncoded)
            ]
            for (name, mode) in modes {
                stage = name + " · A → B"
                let outbound = try a.prepareOutgoingText(text, mode: mode, in: left)
                let decoded = try receive(outbound, mode: mode, client: b, chat: right)
                guard decoded.utf8.elementsEqual(text.utf8) else { throw Failure(stage: stage) }
                stage = name + " · B → A"
                let answer = "B: " + decoded
                let inbound = try b.prepareOutgoingText(answer, mode: mode, in: right)
                let received = try receive(inbound, mode: mode, client: a, chat: left)
                guard received.utf8.elementsEqual(answer.utf8) else { throw Failure(stage: stage) }
                checks.append(name + " · A ↔ B")
                progress(checks.count)
            }
        } catch {
            do { try clean() } catch { throw Failure(stage: "Очистка тестового хранилища") }
            throw Failure(stage: stage)
        }
        do { try clean() } catch { throw Failure(stage: "Очистка тестового хранилища") }
        return checks
    }

    private static func receive(_ wire: String, mode: EXTREMEOutgoingTextMode, client: EXTREMEClient, chat: EXTREMEConversation) throws -> String {
        switch mode {
        case .customEncoding:
            return try EXTREMEClient.decodeCustomText(wire)
        case .encrypted, .encryptedAndCustomEncoded:
            return try client.unprotectText(wire, in: chat)
        }
    }
}
