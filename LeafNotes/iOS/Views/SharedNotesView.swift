//
//  SharedNotesView.swift
//  LeafNotes iOS
//
//  View for notes shared with the user
//

import SwiftUI

struct SharedNotesView: View {
    @EnvironmentObject var notesService: NotesService
    @ObservedObject var viewModel: NotesViewModel
    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LeafTheme.cream
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search Bar
                    SearchBar(text: $viewModel.searchQuery)
                        .padding()

                    // Shared Notes List
                    if viewModel.filteredSharedNotes.isEmpty && !notesService.isLoading {
                        SharedEmptyStateView()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.filteredSharedNotes) { note in
                                    SharedNoteCard(note: note)
                                        .onTapGesture {
                                            viewModel.selectedNote = note
                                            showingEditor = true
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Shared with Me")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingEditor) {
                if let note = viewModel.selectedNote {
                    NoteEditorView(note: note, viewModel: viewModel, isPresented: $showingEditor)
                }
            }
        }
    }
}

// MARK: - Shared Note Card

struct SharedNoteCard: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.2.fill")
                    .foregroundColor(LeafTheme.earthyGreen)

                Text("Shared Note")
                    .font(LeafTheme.roundedFont(size: 12, weight: .medium))
                    .foregroundColor(LeafTheme.earthyGreen)

                Spacer()
            }

            Text(note.title)
                .font(LeafTheme.roundedFont(size: 18, weight: .semibold))
                .foregroundColor(LeafTheme.deepOlive)
                .lineLimit(1)

            Text(note.snippet)
                .font(LeafTheme.roundedFont(size: 14, weight: .regular))
                .foregroundColor(LeafTheme.earthyGreen)
                .lineLimit(2)

            Text(note.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(LeafTheme.roundedFont(size: 12, weight: .regular))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
        }
        .padding()
        .glassyCard()
    }
}

// MARK: - Empty State

struct SharedEmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2")
                .font(.system(size: 80))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.5))

            Text("No Shared Notes")
                .font(LeafTheme.roundedFont(size: 24, weight: .semibold))
                .foregroundColor(LeafTheme.deepOlive)

            Text("Notes shared with you will appear here")
                .font(LeafTheme.roundedFont(size: 16))
                .foregroundColor(LeafTheme.earthyGreen)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    SharedNotesView(viewModel: NotesViewModel(notesService: NotesService()))
        .environmentObject(NotesService())
}
