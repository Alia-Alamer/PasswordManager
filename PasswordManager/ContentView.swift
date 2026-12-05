//
//  ContentView.swift
//  PasswordManager
//
//  Created by alia alamer on 18.11.26.
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel = ManagerViewModel()
    @State private var showingAddScreen = false
    @State private var selectedEntry: PasswordItem? = nil

    var body: some View {
        NavigationStack {
            List {
                if viewModel.isLoading && viewModel.entries.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else if viewModel.entries.isEmpty {
                    ContentUnavailableView(
                        "Keine Einträge",
                        systemImage: "lock.fill",
                        description: Text("Tippe auf +, um ein neues Passwort hinzuzufügen.")
                    )
                } else {
                    ForEach(viewModel.entries) { entry in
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

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.subheadline)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                        .frame(maxWidth: .infinity, alignment: .leading)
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
                AddEntryView { title, username, password in
                    await viewModel.addEntry(
                        title: title,
                        username: username,
                        password: password
                    )
                }
            }
            .navigationDestination(item: $selectedEntry) { entry in
                DetailView(entry: entry, viewModel: viewModel)
            }
            .task {
                await viewModel.loadEntries()
            }
        }
    }
}

#Preview {
    ContentView()
}
