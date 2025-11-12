//
//  LeafNotesApp_watchOS.swift
//  LeafNotes watchOS
//
//  Main app entry point for watchOS
//

import SwiftUI
import Firebase

@main
struct LeafNotesApp_watchOS: App {
    @StateObject private var authService = AuthService()
    @StateObject private var notesService = NotesService()

    init() {
        // Firebase is configured in FirebaseService.shared
        _ = FirebaseService.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView_watchOS()
                .environmentObject(authService)
                .environmentObject(notesService)
                .onChange(of: authService.currentUser) { oldValue, newValue in
                    if let userId = newValue?.uid {
                        notesService.startListening(userId: userId)
                    } else {
                        notesService.stopListening()
                    }
                }
        }
    }
}
