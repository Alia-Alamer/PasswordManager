//
//  PasswordItem.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import Foundation

struct PasswordItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let username: String
}
