import Foundation
import Security

nonisolated enum KeychainDeletionResult: Sendable, Equatable {
    case deleted
    case notFound
    case failed(OSStatus)

    var isSuccessful: Bool {
        switch self {
        case .deleted, .notFound: return true
        case .failed: return false
        }
    }
}

/// A typed read, so callers that read-modify-write or back up a secret can
/// tell "nothing stored" apart from "could not read" and "unreadable".
nonisolated enum KeychainReadResult: Sendable, Equatable {
    case found([String])
    case notFound
    case failed(OSStatus)
    /// An item exists but its payload could not be decoded.
    case corrupt

    /// Passwords when the read is conclusive (found or definitely absent);
    /// nil when acting on the result could lose data.
    var conclusivePasswords: [String]? {
        switch self {
        case .found(let passwords): return passwords
        case .notFound: return []
        case .failed, .corrupt: return nil
        }
    }
}

nonisolated final class KeychainService: Sendable {
    static let shared = KeychainService()
    private let serviceIdentifier = "com.fastfillbrowser.credentials"
    /// Magic prefix tagging a payload as a JSON-encoded list of passwords.
    /// Single-password legacy entries are stored as plain UTF-8 strings, so a
    /// prefix that is not a valid password character keeps the two formats
    /// unambiguous.
    private let multiPrefix = "\u{01}FFBMULTI:"

    private init() {}

    @discardableResult
    func savePassword(_ password: String, for credentialID: String) -> Bool {
        savePasswords([password], for: credentialID)
    }

    @discardableResult
    func savePasswords(_ passwords: [String], for credentialID: String) -> Bool {
        let nonEmptyPasswords = passwords.filter { !$0.isEmpty }
        guard !nonEmptyPasswords.isEmpty else { return false }

        let payload: String
        if nonEmptyPasswords.count == 1 {
            payload = nonEmptyPasswords[0]
        } else {
            guard let data = try? JSONEncoder().encode(nonEmptyPasswords),
                  let json = String(data: data, encoding: .utf8) else { return false }
            payload = multiPrefix + json
        }

        guard let data = payload.data(using: .utf8) else { return false }
        let itemQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceIdentifier,
            kSecAttrAccount as String: credentialID
        ]
        let updatedValues: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        let updateStatus = SecItemUpdate(itemQuery as CFDictionary, updatedValues as CFDictionary)
        if updateStatus == errSecSuccess { return true }
        guard updateStatus == errSecItemNotFound else { return false }

        let newItem = itemQuery.merging(updatedValues) { _, new in new }
        return SecItemAdd(newItem as CFDictionary, nil) == errSecSuccess
    }

    func getPassword(for credentialID: String) -> String? {
        getPasswords(for: credentialID).first
    }

    /// Lenient read for fill paths: any failure reads as "no passwords".
    /// Callers that write back or back up a secret must use
    /// `readPasswords(for:)` instead.
    func getPasswords(for credentialID: String) -> [String] {
        if case .found(let passwords) = readPasswords(for: credentialID) { return passwords }
        return []
    }

    func readPasswords(for credentialID: String) -> KeychainReadResult {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceIdentifier,
            kSecAttrAccount as String: credentialID,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return .notFound }
        guard status == errSecSuccess else { return .failed(status) }
        guard let data = result as? Data, let raw = String(data: data, encoding: .utf8) else {
            return .corrupt
        }
        if raw.hasPrefix(multiPrefix) {
            let json = String(raw.dropFirst(multiPrefix.count))
            guard let jsonData = json.data(using: .utf8),
                  let list = try? JSONDecoder().decode([String].self, from: jsonData) else {
                return .corrupt
            }
            return .found(list)
        }
        return .found([raw])
    }

    /// Puts a backup taken with `readPasswords` back exactly: rewrites the
    /// stored list, or deletes the item if nothing was stored before.
    @discardableResult
    func restore(_ backup: [String], for credentialID: String) -> Bool {
        let kept = backup.filter { !$0.isEmpty }
        if kept.isEmpty { return deletePasswordResult(for: credentialID).isSuccessful }
        return savePasswords(kept, for: credentialID)
    }

    func batchGetPasswords(for credentialIDs: [String]) -> [String: [String]] {
        var results: [String: [String]] = [:]
        for id in credentialIDs {
            let passwords = getPasswords(for: id)
            if !passwords.isEmpty {
                results[id] = passwords
            }
        }
        return results
    }

    func deletePasswordResult(for credentialID: String) -> KeychainDeletionResult {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceIdentifier,
            kSecAttrAccount as String: credentialID
        ]

        let status = SecItemDelete(query as CFDictionary)
        switch status {
        case errSecSuccess: return .deleted
        case errSecItemNotFound: return .notFound
        default: return .failed(status)
        }
    }

    @discardableResult
    func deletePassword(for credentialID: String) -> Bool {
        deletePasswordResult(for: credentialID).isSuccessful
    }
}
