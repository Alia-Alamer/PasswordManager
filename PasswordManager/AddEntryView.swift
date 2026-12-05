//
//  AddEntryView.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import SwiftUI

struct AddEntryView: View {
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var username = ""
    @State private var password = ""
    @State private var isSaving = false

    var onSave: (String, String, String) async -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            // Abbrechen-Button oben links
            Button("Abbrechen") {
                dismiss()
            }
            .foregroundColor(.green)
            .font(.body)

            // Große Überschrift
            Text("Neuer Eintrag")
                .font(.largeTitle)
                .bold()

            // Gruppierte Box für Titel, Benutzername und Passwort
            VStack(alignment: .leading, spacing: 0) {
                TextField("Titel", text: $title)
                    .padding()

                Divider()
                    .padding(.leading)

                TextField("Benutzername", text: $username)
                    .padding()

                Divider()
                    .padding(.leading)

                SecureField("Passwort", text: $password)
                    .padding()
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text("Das Passwort wird mit Face ID geschützt. Ein Gerätecode muss eingerichtet sein.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)

            Spacer()

            // Speichern-Button
            Button(action: {
                Task {
                    isSaving = true
                    await onSave(title, username, password)
                    isSaving = false
                    dismiss()
                }
            }) {
                HStack {
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                    }
                    Text("Speichern")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(title.isEmpty || password.isEmpty ? Color.gray : Color.green)
                .cornerRadius(12)
            }
            .disabled(title.isEmpty || password.isEmpty || isSaving)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    AddEntryView { title, username, password in
        print("Gespeichert: \(title), \(username), \(password)")
    }
}
