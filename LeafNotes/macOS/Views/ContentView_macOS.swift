//
//  ContentView_macOS.swift
//  LeafNotes macOS
//
//  Root content view for macOS with sidebar navigation
//

import SwiftUI

struct ContentView_macOS: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        Group {
            if authService.isAuthenticated {
                MainView_macOS()
            } else {
                AuthenticationView()
            }
        }
        .animation(.easeInOut, value: authService.isAuthenticated)
    }
}

struct MainView_macOS: View {
    @EnvironmentObject var notesService: NotesService
    @StateObject private var viewModel: NotesViewModel
    @State private var selection: SidebarItem? = .myNotes

    enum SidebarItem: Hashable {
        case myNotes
        case shared
        case settings
    }

    init() {
        _viewModel = StateObject(wrappedValue: NotesViewModel(notesService: NotesService()))
    }

    var body: some View {
        NavigationSplitView {
            // Sidebar
            List(selection: $selection) {
                NavigationLink(value: SidebarItem.myNotes) {
                    Label("My Notes", systemImage: "note.text")
                }

                NavigationLink(value: SidebarItem.shared) {
                    Label("Shared", systemImage: "person.2.fill")
                }

                Divider()

                NavigationLink(value: SidebarItem.settings) {
                    Label("Settings", systemImage: "gearshape.fill")
                }
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 250)
            .background(LeafTheme.cream)
        } detail: {
            // Detail View
            ZStack {
                LeafTheme.cream
                    .ignoresSafeArea()

                switch selection {
                case .myNotes:
                    NotesListView_macOS(viewModel: viewModel)
                case .shared:
                    SharedNotesView(viewModel: viewModel)
                case .settings:
                    SettingsView()
                case .none:
                    Text("Select an item")
                        .font(LeafTheme.roundedFont(size: 20))
                        .foregroundColor(LeafTheme.earthyGreen)
                }
            }
        }
    }
}

#Preview {
    ContentView_macOS()
        .environmentObject(AuthService())
        .environmentObject(NotesService())
}
