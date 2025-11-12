//
//  LeafNotesApp.swift
//  LeafNotes iOS
//
//  Main app entry point for iOS
//

import SwiftUI
import Firebase

@main
struct LeafNotesApp: App {
    @StateObject private var authService = AuthService()
    @StateObject private var notesService = NotesService()

    init() {
        // Firebase is configured in FirebaseService.shared
        _ = FirebaseService.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(notesService)
                .preferredColorScheme(.light)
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
