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

    func save(item: PasswordItem, password: String) async throws {
        guard let passwordData = password.data(using: .utf8) else {
            throw KeychainError(message: "Passwort konnte nicht umgewandelt werden")
        }

        var error: Unmanaged<CFError>?
        guard let accessControl = SecAccessControlCreateWithFlags(
            nil,
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
            .biometryCurrentSet,
            &error
        ) else {
            throw KeychainError(message: "Face-ID-Schutz konnte nicht erstellt werden")
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: item.id.uuidString,
            kSecValueData as String: passwordData,
            kSecAttrAccessControl as String: accessControl
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        if status == errSecSuccess {
            return
        }

        if status == errSecDuplicateItem {
            let searchQuery: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: item.id.uuidString
            ]

            let updateAttributes: [String: Any] = [
                kSecValueData as String: passwordData
            ]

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

    func loadPassword(for item: PasswordItem) async throws -> String {
        let context = LAContext()
        context.localizedReason = "Face ID zum Anzeigen des Passworts verwenden"

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: item.id.uuidString,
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

    func delete(item: PasswordItem) async throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: item.id.uuidString
        ]

        let status = SecItemDelete(query as CFDictionary)

        if status == errSecSuccess || status == errSecItemNotFound {
            return
        }

        throw KeychainError(message: "Fehler beim Löschen: \(status)")
    }
}
