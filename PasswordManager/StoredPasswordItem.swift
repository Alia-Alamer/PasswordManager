//
//  StoredPasswordItem.swift
//  PasswordManager
//
//  Created by alia alamer on 22.11.26.
//

import Foundation

struct StoredPasswordItem: Codable {
    let id: UUID
    let title: String
    let username: String

    var passwordItem: PasswordItem {
        PasswordItem(id: id, title: title, username: username)
    }
}
