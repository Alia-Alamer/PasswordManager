//
//  DetailView.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import SwiftUI

struct DetailView: View {
    let entry: PasswordItem
    @Bindable var viewModel: ManagerViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var password: String? = nil
    @State private var isLoadingPassword = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Zurück-Button
            Button {
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .fontWeight(.semibold)
                    Text("Passwörter")
                }
            }
            .foregroundStyle(.green)
            .font(.body)

            // Titel
            Text(entry.title)
                .font(.largeTitle)
                .fontWeight(.bold)

            // Gruppierte Box für Benutzername und Passwort
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Benutzername")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(entry.username)
                        .font(.body)
                }
                .padding()

                Divider()
                    .padding(.leading)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Passwort")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let password {
                        Text(password)
                            .font(.body)
                    } else if isLoadingPassword {
                        ProgressView()
                    } else {
                        Text("••••••••••")
                            .font(.body)
                    }
                }
                .padding()
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 4)
            }

            Spacer()

            // Passwort anzeigen Button
            Button {
                Task {
                    isLoadingPassword = true
                    password = await viewModel.loadPassword(for: entry.id)
                    isLoadingPassword = false
                }
            } label: {
                Text(password == nil ? "Mit Face ID anzeigen" : "Erneut anzeigen")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .cornerRadius(12)
            }
            .padding(.horizontal)

            // Löschen Button
            Button {
                showDeleteConfirmation = true
            } label: {
                Text("Eintrag löschen")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .background(Color(.systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog(
            "Eintrag löschen?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Löschen", role: .destructive) {
                Task {
                    await viewModel.delete(id: entry.id)
                    dismiss()
                }
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Der Eintrag wird unwiderruflich aus der Keychain entfernt.")
        }
    }
}

#Preview {
    DetailView(entry: PasswordItem(title: "GitHub", username: "mhuber"), viewModel: ManagerViewModel())
}
