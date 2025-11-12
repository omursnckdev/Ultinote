//
//  ContentView_watchOS.swift
//  LeafNotes watchOS
//
//  Root content view for watchOS
//

import SwiftUI

struct ContentView_watchOS: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        Group {
            if authService.isAuthenticated {
                NotesListView_watchOS()
            } else {
                WatchAuthView()
            }
        }
    }
}

// MARK: - Watch Auth View

struct WatchAuthView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 40))
                .foregroundColor(LeafTheme.earthyGreen)

            Text("LeafNotes")
                .font(LeafTheme.roundedFont(size: 20, weight: .bold))
                .foregroundColor(LeafTheme.deepOlive)

            Text("Sign in on your iPhone to sync notes")
                .font(LeafTheme.roundedFont(size: 12))
                .foregroundColor(LeafTheme.earthyGreen)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

#Preview {
    ContentView_watchOS()
        .environmentObject(AuthService())
        .environmentObject(NotesService())
}
