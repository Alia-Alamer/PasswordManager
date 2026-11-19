//
//  ContentView.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import SwiftUI

struct ContentView: View {
    @State private var entries: [PasswordItem] = [
        PasswordItem(title: "GitHub", username: "mhuber"),
        PasswordItem(title: "Moodle FH", username: "maria.huber")
    ]
    
    @State private var showingAddScreen = false
    @State private var selectedEntry: PasswordItem? = nil

    var body: some View {
        NavigationStack {
            List {
                ForEach(entries) { entry in
                    Button {
                        selectedEntry = entry
                    } label: {
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.secondary)
                            VStack(alignment: .leading) {
                                Text(entry.title)
                                    .font(.headline)
                                Text(entry.username)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Passwörter")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddScreen = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title3)
                            .bold()
                    }
                }
            }
            .sheet(isPresented: $showingAddScreen) {
                AddEntryView { newTitle, newUsername in
                    let entry = PasswordItem(title: newTitle, username: newUsername)
                    entries.append(entry)
                }
            }
            .navigationDestination(item: $selectedEntry) { entry in
                DetailView(entry: entry)
            }
        }
    }
}

#Preview {
    ContentView()
}
