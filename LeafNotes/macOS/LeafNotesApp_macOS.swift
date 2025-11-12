//
//  LeafNotesApp_macOS.swift
//  LeafNotes macOS
//
//  Main app entry point for macOS
//

import SwiftUI
import Firebase

@main
struct LeafNotesApp_macOS: App {
    @StateObject private var authService = AuthService()
    @StateObject private var notesService = NotesService()

    init() {
        // Firebase is configured in FirebaseService.shared
        _ = FirebaseService.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView_macOS()
                .environmentObject(authService)
                .environmentObject(notesService)
                .preferredColorScheme(.light)
                .frame(minWidth: 800, minHeight: 600)
                .onChange(of: authService.currentUser) { oldValue, newValue in
                    if let userId = newValue?.uid {
                        notesService.startListening(userId: userId)
                    } else {
                        notesService.stopListening()
                    }
                }
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Note") {
                    // Handle new note creation
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }

        Settings {
            SettingsView()
                .environmentObject(authService)
                .frame(width: 500, height: 400)
        }
    }
}
