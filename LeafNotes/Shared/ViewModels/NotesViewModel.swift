//
//  NotesViewModel.swift
//  LeafNotes
//
//  ViewModel for managing notes operations
//

import Foundation
import Combine

@MainActor
class NotesViewModel: ObservableObject {
    @Published var selectedNote: Note?
    @Published var isEditing = false
    @Published var searchQuery = ""
    @Published var showingShareSheet = false
    @Published var showingDeleteAlert = false
    @Published var noteToDelete: Note?

    private let notesService: NotesService
    private var cancellables = Set<AnyCancellable>()

    var filteredNotes: [Note] {
        if searchQuery.isEmpty {
            return notesService.notes
        }
        return notesService.searchNotes(query: searchQuery)
    }

    var filteredSharedNotes: [Note] {
        if searchQuery.isEmpty {
            return notesService.sharedNotes
        }
        return notesService.sharedNotes.filter {
            $0.title.lowercased().contains(searchQuery.lowercased()) ||
            $0.content.lowercased().contains(searchQuery.lowercased())
        }
    }

    init(notesService: NotesService) {
        self.notesService = notesService
    }

    // MARK: - Note Operations

    func createNewNote() {
        let newNote = Note(
            title: "Untitled Note",
            content: "",
            ownerId: "",
            timestamp: Date()
        )
        selectedNote = newNote
        isEditing = true
    }

    func saveNote(_ note: Note) async {
        do {
            if note.id == nil {
                try await notesService.createNote(note)
            } else {
                try await notesService.updateNote(note)
            }
            isEditing = false
            selectedNote = nil
        } catch {
            print("Error saving note: \(error.localizedDescription)")
        }
    }

    func deleteNote(_ note: Note) async {
        do {
            try await notesService.deleteNote(note)
            if selectedNote?.id == note.id {
                selectedNote = nil
            }
        } catch {
            print("Error deleting note: \(error.localizedDescription)")
        }
    }

    func togglePin(_ note: Note) async {
        do {
            try await notesService.togglePin(note)
        } catch {
            print("Error toggling pin: \(error.localizedDescription)")
        }
    }

    func confirmDelete(_ note: Note) {
        noteToDelete = note
        showingDeleteAlert = true
    }

    // MARK: - Sharing

    func shareNote(_ note: Note, withEmail email: String) async {
        // In a real app, you'd look up the user by email first
        // For now, we'll just use the email as the userId
        do {
            try await notesService.shareNote(note, withUserId: email)
        } catch {
            print("Error sharing note: \(error.localizedDescription)")
        }
    }
}
