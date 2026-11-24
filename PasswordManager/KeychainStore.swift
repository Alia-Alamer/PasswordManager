//
//  KeychainStore.swift
//  PasswordManager
//
//  Created by alia alamer on 22.11.26.
//

import Foundation
import Security
import LocalAuthentication

struct KeychainError: Error {
    let message: String
}

actor KeychainStore {
    private let service = "de.fh.PasswordManager"
    private let metaSuffix = ".meta"
    private let passwordSuffix = ".password"

    private func metaAccount(for id: UUID) -> String {
        id.uuidString + metaSuffix
    }

    private func passwordAccount(for id: UUID) -> String {
        id.uuidString + passwordSuffix
    }

    func save(id: UUID, metaData: Data, passwordData: Data) async throws {
        try await saveData(account: metaAccount(for: id), data: metaData, protected: false)
        try await saveData(account: passwordAccount(for: id), data: passwordData, protected: true)
    }

    private func saveData(account: String, data: Data, protected: Bool) async throws {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]

        if protected {
            var error: Unmanaged<CFError>?
            guard let accessControl = SecAccessControlCreateWithFlags(
                nil,
                kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                .biometryCurrentSet,
                &error
            ) else {
                throw KeychainError(message: "Face-ID-Schutz konnte nicht erstellt werden")
            }
            query[kSecAttrAccessControl as String] = accessControl
        }

        let status = SecItemAdd(query as CFDictionary, nil)

        if status == errSecSuccess {
            return
        }

        if status == errSecDuplicateItem {
            let searchQuery: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account
            ]

            var updateAttributes: [String: Any] = [
                kSecValueData as String: data
            ]

            if protected {
                var error: Unmanaged<CFError>?
                guard let accessControl = SecAccessControlCreateWithFlags(
                    nil,
                    kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                    .biometryCurrentSet,
                    &error
                ) else {
                    throw KeychainError(message: "Face-ID-Schutz konnte nicht erstellt werden")
                }
                updateAttributes[kSecAttrAccessControl as String] = accessControl
            }

            let updateStatus = SecItemUpdate(
                searchQuery as CFDictionary,
                updateAttributes as CFDictionary
            )

            if updateStatus == errSecSuccess {
                return
            } else {
                throw KeychainError(message: "Eintrag konnte nicht aktualisiert werden")
            }
        }

        throw KeychainError(message: "Fehler beim Speichern: \(status)")
    }

    func loadAllMetaData() async throws -> [Data] {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecMatchLimit as String: kSecMatchLimitAll,
            kSecReturnAttributes as String: true,
            kSecReturnData as String: true
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return []
        }

        guard status == errSecSuccess else {
            throw KeychainError(message: "Fehler beim Laden der Einträge: \(status)")
        }

        guard let items = result as? [[String: Any]] else {
            return []
        }

        return items.compactMap { attributes -> Data? in
            guard let account = attributes[kSecAttrAccount as String] as? String,
                  account.hasSuffix(metaSuffix),
                  let data = attributes[kSecValueData as String] as? Data else {
                return nil
            }
            return data
        }
    }

    func loadPassword(for id: UUID) async throws -> String {
        let context = LAContext()
        context.localizedReason = "Face ID zum Anzeigen des Passworts verwenden"

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: passwordAccount(for: id),
            kSecReturnData as String: true,
            kSecUseAuthenticationContext as String: context,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecSuccess {
            guard let data = result as? Data,
                  let password = String(data: data, encoding: .utf8) else {
                throw KeychainError(message: "Passwort konnte nicht gelesen werden")
            }
            return password
        }

        if status == errSecItemNotFound {
            throw KeychainError(message: "Eintrag nicht gefunden")
        }

        if status == errSecUserCanceled {
            throw KeychainError(message: "Face ID abgebrochen")
        }

        if status == errSecAuthFailed {
            throw KeychainError(message: "Face ID nicht erkannt oder neu eingerichtet")
        }

        throw KeychainError(message: "Fehler beim Laden: \(status)")
    }

    func delete(id: UUID) async throws {
        try await delete(account: metaAccount(for: id))
        try await delete(account: passwordAccount(for: id))
    }

    private func delete(account: String) async throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)

        if status == errSecSuccess || status == errSecItemNotFound {
            return
        }

        throw KeychainError(message: "Fehler beim Löschen: \(status)")
    }
}
