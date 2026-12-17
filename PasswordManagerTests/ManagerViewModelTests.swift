//
//  PasswordManagerTests.swift
//  PasswordManagerTests
//
//  Created by alia alamer on 06.12.26.
//

import Testing
import Foundation
@testable import PasswordManager

struct ManagerViewModelTests {

    @Test @MainActor func validInputDoesNotShowError() async throws {
        let viewModel = ManagerViewModel()
        await viewModel.addEntry(title: "GitHub", username: "alia", password: "password321")
        #expect(viewModel.errorMessage == nil)
    }
    
    @Test @MainActor func emptyTitleShowsError() async throws {
        let viewModel = ManagerViewModel()
        await viewModel.addEntry(title: "", username: "alia", password: "password321")
        #expect(viewModel.errorMessage == "Titel und Passwort sind erforderlich")
    }
    
    @Test @MainActor func emptyPasswordShowsError() async throws {
        let viewModel = ManagerViewModel()
        await viewModel.addEntry(title: "GitHub", username: "alia", password: "")
        #expect(viewModel.errorMessage == "Titel und Passwort sind erforderlich")
    }

}
