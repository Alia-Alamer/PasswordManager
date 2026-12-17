//
//  ManagerViewModel.swift
//  PasswordManager
//
//  Created by alia alamer on 22.11.26.
//

import Foundation
import Observation
import LocalAuthentication

@MainActor
@Observable
class ManagerViewModel {
    var entries: [PasswordItem] = []
    var errorMessage: String? = nil
    var isLoading = false

    private let store = KeychainStore()

    func loadEntries() async {
        isLoading = true
        errorMessage = nil

        do {
            let metaDataList = try await store.loadAllMetaData()
            let loaded = metaDataList.compactMap { data -> PasswordItem? in
                guard let stored = try? JSONDecoder().decode(StoredPasswordItem.self, from: data) else {
                    return nil
                }
                return stored.passwordItem
            }
            entries = loaded
        } catch {
            errorMessage = "Einträge konnten nicht geladen werden"
        }

        isLoading = false
    }

    func addEntry(title: String, username: String, password: String) async {
        guard !title.isEmpty, !password.isEmpty else {
            errorMessage = "Titel und Passwort sind erforderlich"
            return
        }

        errorMessage = nil
        let id = UUID()
        let stored = StoredPasswordItem(id: id, title: title, username: username)
        let item = stored.passwordItem

        do {
            let metaData = try JSONEncoder().encode(stored)
            guard let passwordData = password.data(using: .utf8) else {
                throw KeychainError(message: "Passwort konnte nicht umgewandelt werden")
            }
            try await store.save(id: id, metaData: metaData, passwordData: passwordData)
            entries.append(item)
        } catch {
            errorMessage = "Eintrag konnte nicht gespeichert werden"
        }
    }

    func loadPassword(for id: UUID) async -> String? {
        errorMessage = nil

        #if targetEnvironment(simulator)
        let authenticated = await authenticateForSimulator()
        guard authenticated else {
            errorMessage = "Face ID wurde abgebrochen."
            return nil
        }
        #endif

        do {
            return try await store.loadPassword(for: id)
        } catch let error as KeychainError {
            handleKeychainError(error)
            return nil
        } catch {
            errorMessage = "Unbekannter Fehler"
            return nil
        }
    }

    func delete(id: UUID) async {
        errorMessage = nil

        do {
            try await store.delete(id: id)
            entries.removeAll { $0.id == id }
        } catch {
            errorMessage = "Eintrag konnte nicht gelöscht werden"
        }
    }

    private func handleKeychainError(_ error: KeychainError) {
        switch error.message {
        case "Eintrag nicht gefunden":
            errorMessage = "Der Eintrag wurde nicht gefunden."
        case "Face ID abgebrochen":
            errorMessage = "Face ID wurde abgebrochen. Versuche es erneut."
        case "Face ID nicht erkannt oder neu eingerichtet":
            errorMessage = "Face ID wurde neu eingerichtet. Lege den Eintrag neu an."
        default:
            errorMessage = error.message
        }
    }

    #if targetEnvironment(simulator)
    private func authenticateForSimulator() async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return false
        }

        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Face ID zum Anzeigen des Passworts verwenden"
            )
        } catch {
            return false
        }
    }
    #endif
}

