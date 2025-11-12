//
//  NotesListView_macOS.swift
//  LeafNotes macOS
//
//  Notes list optimized for macOS with table view
//

import SwiftUI

struct NotesListView_macOS: View {
    @EnvironmentObject var notesService: NotesService
    @ObservedObject var viewModel: NotesViewModel
    @State private var selectedNoteId: String?
    @State private var showingEditor = false

    var body: some View {
        HSplitView {
            // Notes List
            VStack(spacing: 0) {
                // Search Bar
                SearchBar(text: $viewModel.searchQuery)
                    .padding()

                // Notes Table
                if viewModel.filteredNotes.isEmpty {
                    Spacer()
                    EmptyStateView()
                    Spacer()
                } else {
                    List(selection: $selectedNoteId) {
                        ForEach(viewModel.filteredNotes) { note in
                            NoteRow_macOS(note: note, viewModel: viewModel)
                                .tag(note.id)
                        }
                    }
                    .listStyle(.sidebar)
                }

                // New Note Button
                HStack {
                    Button {
                        viewModel.createNewNote()
                        showingEditor = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("New Note")
                        }
                    }
                    .primaryButton()
                    .padding()

                    Spacer()
                }
                .background(LeafTheme.cream.opacity(0.8))
            }
            .frame(minWidth: 300, maxWidth: 400)
            .background(LeafTheme.cream)

            // Note Editor (Detail)
            if let noteId = selectedNoteId,
               let note = viewModel.filteredNotes.first(where: { $0.id == noteId }) {
                NoteEditor_macOS(note: note, viewModel: viewModel)
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "note.text")
                        .font(.system(size: 80))
                        .foregroundColor(LeafTheme.earthyGreen.opacity(0.5))

                    Text("Select a note to view")
                        .font(LeafTheme.roundedFont(size: 20))
                        .foregroundColor(LeafTheme.earthyGreen)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(LeafTheme.cream)
            }
        }
        .sheet(isPresented: $showingEditor) {
            if let note = viewModel.selectedNote {
                NoteEditorView(note: note, viewModel: viewModel, isPresented: $showingEditor)
                    .frame(width: 600, height: 500)
            }
        }
    }
}

// MARK: - Note Row for macOS

struct NoteRow_macOS: View {
    let note: Note
    @ObservedObject var viewModel: NotesViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(note.title)
                    .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                    .foregroundColor(LeafTheme.deepOlive)
                    .lineLimit(1)

                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 10))
                        .foregroundColor(LeafTheme.burntAmber)
                }

                Spacer()
            }

            Text(note.snippet)
                .font(LeafTheme.roundedFont(size: 13))
                .foregroundColor(LeafTheme.earthyGreen)
                .lineLimit(2)

            Text(note.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(LeafTheme.roundedFont(size: 11))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button {
                Task {
                    await viewModel.togglePin(note)
                }
            } label: {
                Label(note.isPinned ? "Unpin" : "Pin", systemImage: "pin")
            }

            Button {
                viewModel.showingShareSheet = true
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
            }

            Divider()

            Button(role: .destructive) {
                viewModel.confirmDelete(note)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Note Editor for macOS

struct NoteEditor_macOS: View {
    @ObservedObject var viewModel: NotesViewModel
    @State private var note: Note
    @State private var hasUnsavedChanges = false

    init(note: Note, viewModel: NotesViewModel) {
        _note = State(initialValue: note)
        self.viewModel = viewModel
    }

    var body: some View {
        VStack(spacing: 0) {
            // Title Field
            TextField("Title", text: $note.title)
                .font(LeafTheme.roundedFont(size: 32, weight: .bold))
                .foregroundColor(LeafTheme.deepOlive)
                .textFieldStyle(.plain)
                .padding()
                .onChange(of: note.title) { _, _ in
                    hasUnsavedChanges = true
                }

            Divider()
                .background(LeafTheme.earthyGreen.opacity(0.2))

            // Content Editor
            TextEditor(text: $note.content)
                .font(LeafTheme.roundedFont(size: 16))
                .foregroundColor(LeafTheme.deepOlive)
                .scrollContentBackground(.hidden)
                .padding()
                .onChange(of: note.content) { _, _ in
                    hasUnsavedChanges = true
                }

            // Toolbar
            HStack {
                Text("Last edited: \(note.timestamp.formatted())")
                    .font(LeafTheme.roundedFont(size: 12))
                    .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))

                Spacer()

                if hasUnsavedChanges {
                    Button("Save") {
                        Task {
                            await viewModel.saveNote(note)
                            hasUnsavedChanges = false
                        }
                    }
                    .primaryButton()
                }
            }
            .padding()
            .background(LeafTheme.cream.opacity(0.8))
        }
        .background(LeafTheme.cream)
    }
}

#Preview {
    NotesListView_macOS(viewModel: NotesViewModel(notesService: NotesService()))
        .environmentObject(NotesService())
}
