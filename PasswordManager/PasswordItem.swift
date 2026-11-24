//
//  PasswordItem.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import Foundation

struct PasswordItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let username: String

    init(id: UUID = UUID(), title: String, username: String) {
        self.id = id
        self.title = title
        self.username = username
    }
}
