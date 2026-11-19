//
//  DetailView.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import SwiftUI

struct DetailView: View {
    let entry: PasswordItem
    @State private var isUnlocked = false
    @State private var showAuthError = false
    @State private var isKeyInvalid = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .fontWeight(.semibold)
                Text("Passwörter")
            }
            .foregroundStyle(.green)
            .font(.body)

            // Titel
            Text("GitHub")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Gruppierte Box für Benutzername und Passwort
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Benutzername")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("mhuber")
                        .font(.body)
                }
                .padding()

                Divider()
                    .padding(.leading)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Passwort")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("••••••••••")
                        .font(.body)
                }
                .padding()
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .background(Color(.systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    DetailView(entry: PasswordItem(title: "GitHub", username: "mhuber"))
}
