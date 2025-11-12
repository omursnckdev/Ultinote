//
//  MainTabView.swift
//  LeafNotes iOS
//
//  Main tab navigation
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var notesService: NotesService
    @EnvironmentObject var foldersService: FoldersService
    @StateObject private var viewModel: NotesViewModel

    init() {
        // We'll inject the service from environment
        _viewModel = StateObject(wrappedValue: NotesViewModel(notesService: NotesService()))
    }

    var body: some View {
        TabView {
            NotesListView(viewModel: viewModel)
                .tabItem {
                    Label("Notes", systemImage: "note.text")
                }

            FolderListView()
                .tabItem {
                    Label("Folders", systemImage: "folder.fill")
                }

            SharedNotesView(viewModel: viewModel)
                .tabItem {
                    Label("Shared", systemImage: "person.2.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(LeafTheme.goldenSand)
        .onAppear {
            // Update viewModel's notesService reference
            let _ = viewModel
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthService())
        .environmentObject(NotesService())
}
