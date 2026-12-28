import Foundation
import Security

// Match the generic-password attributes used by the EXTREME stores.
let query: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: "EXTREME.Buildkite.probe",
    kSecAttrAccount as String: UUID().uuidString
]
var item = query
item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
item[kSecValueData as String] = Data(repeating: 0, count: 32)

func check(_ status: OSStatus, _ operation: String) {
    guard status == errSecSuccess else {
        print("Keychain probe \(operation) failed with OSStatus \(status)")
        exit(1)
    }
}

check(SecItemAdd(item as CFDictionary, nil), "SecItemAdd")
var read = query
read[kSecReturnData as String] = true
read[kSecMatchLimit as String] = kSecMatchLimitOne
var result: CFTypeRef?
check(SecItemCopyMatching(read as CFDictionary, &result), "SecItemCopyMatching")
guard (result as? Data) == (item[kSecValueData as String] as? Data) else {
    print("Unexpected data from the test keychain")
    exit(1)
}
check(SecItemDelete(query as CFDictionary), "SecItemDelete")
print("Keychain probe passed")
