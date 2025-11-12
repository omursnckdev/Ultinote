//
//  NotesService.swift
//  LeafNotes
//
//  Firestore service for realtime note synchronization
//

import Foundation
import Firebase
import FirebaseFirestore
import Combine

@MainActor
class NotesService: ObservableObject {
    @Published var notes: [Note] = []
    @Published var sharedNotes: [Note] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var notesListener: ListenerRegistration?
    private var sharedNotesListener: ListenerRegistration?
    private let firebaseService = FirebaseService.shared
    private var currentUserId: String?

    // MARK: - Initialize Listener

    func startListening(userId: String) {
        self.currentUserId = userId
        setupNotesListener(userId: userId)
        setupSharedNotesListener(userId: userId)
    }

    func stopListening() {
        notesListener?.remove()
        sharedNotesListener?.remove()
        notes = []
        sharedNotes = []
        currentUserId = nil
    }

    // MARK: - Owned Notes Listener

    private func setupNotesListener(userId: String) {
        notesListener?.remove()

        notesListener = firebaseService.notesCollection(for: userId)
            .order(by: "isPinned", descending: true)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    self.errorMessage = "Error fetching notes: \(error.localizedDescription)"
                    return
                }

                guard let documents = snapshot?.documents else { return }

                self.notes = documents.compactMap { doc in
                    Note.fromDictionary(doc.data(), id: doc.documentID)
                }

                // Save to App Groups for widgets
                self.saveNotesToAppGroup()
            }
    }

    // MARK: - Shared Notes Listener

    private func setupSharedNotesListener(userId: String) {
        sharedNotesListener?.remove()

        // Query all users' notes where current user is in sharedWith array
        sharedNotesListener = firebaseService.db.collectionGroup("notes")
            .whereField("sharedWith", arrayContains: userId)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    self.errorMessage = "Error fetching shared notes: \(error.localizedDescription)"
                    return
                }

                guard let documents = snapshot?.documents else { return }

                self.sharedNotes = documents.compactMap { doc in
                    Note.fromDictionary(doc.data(), id: doc.documentID)
                }.filter { $0.ownerId != userId } // Exclude own notes

                // Save to App Groups for widgets
                self.saveNotesToAppGroup()
            }
    }

    // MARK: - CRUD Operations

    func createNote(_ note: Note) async throws {
        guard let userId = currentUserId else {
            throw NSError(domain: "NotesService", code: 1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        var newNote = note
        newNote.ownerId = userId
        newNote.timestamp = Date()

        do {
            let _ = try await firebaseService.notesCollection(for: userId)
                .addDocument(data: newNote.toDictionary())
        } catch {
            errorMessage = "Failed to create note: \(error.localizedDescription)"
            throw error
        }
    }

    func updateNote(_ note: Note) async throws {
        guard let noteId = note.id else {
            throw NSError(domain: "NotesService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Note ID is missing"])
        }

        guard let userId = currentUserId else {
            throw NSError(domain: "NotesService", code: 1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        // Determine the owner of the note
        let ownerId = note.ownerId.isEmpty ? userId : note.ownerId

        do {
            try await firebaseService.notesCollection(for: ownerId)
                .document(noteId)
                .setData(note.toDictionary(), merge: true)
        } catch {
            errorMessage = "Failed to update note: \(error.localizedDescription)"
            throw error
        }
    }

    func deleteNote(_ note: Note) async throws {
        guard let noteId = note.id else {
            throw NSError(domain: "NotesService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Note ID is missing"])
        }

        guard let userId = currentUserId else {
            throw NSError(domain: "NotesService", code: 1, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        // Determine the owner of the note
        let ownerId = note.ownerId.isEmpty ? userId : note.ownerId

        do {
            try await firebaseService.notesCollection(for: ownerId)
                .document(noteId)
                .delete()
        } catch {
            errorMessage = "Failed to delete note: \(error.localizedDescription)"
            throw error
        }
    }

    func togglePin(_ note: Note) async throws {
        var updatedNote = note
        updatedNote.isPinned.toggle()
        try await updateNote(updatedNote)
    }

    // MARK: - Sharing

    func shareNote(_ note: Note, withUserId userId: String) async throws {
        guard var noteId = note.id else {
            throw NSError(domain: "NotesService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Note ID is missing"])
        }

        var updatedNote = note
        if !updatedNote.sharedWith.contains(userId) {
            updatedNote.sharedWith.append(userId)
        }

        try await updateNote(updatedNote)
    }

    func unshareNote(_ note: Note, withUserId userId: String) async throws {
        guard var noteId = note.id else {
            throw NSError(domain: "NotesService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Note ID is missing"])
        }

        var updatedNote = note
        updatedNote.sharedWith.removeAll { $0 == userId }

        try await updateNote(updatedNote)
    }

    // MARK: - Search

    func searchNotes(query: String) -> [Note] {
        let allNotes = notes + sharedNotes
        let lowercasedQuery = query.lowercased()

        return allNotes.filter {
            $0.title.lowercased().contains(lowercasedQuery) ||
            $0.content.lowercased().contains(lowercasedQuery) ||
            $0.tags.contains(where: { $0.lowercased().contains(lowercasedQuery) })
        }
    }

    // MARK: - App Groups (for Widgets)

    private func saveNotesToAppGroup() {
        guard let appGroupDefaults = UserDefaults(suiteName: "group.com.leafnotes.shared") else {
            return
        }

        let allNotes = notes + sharedNotes
        let latestNotes = Array(allNotes.prefix(10))

        if let encoded = try? JSONEncoder().encode(latestNotes) {
            appGroupDefaults.set(encoded, forKey: "latestNotes")
            appGroupDefaults.synchronize()
        }
    }

    static func loadNotesFromAppGroup() -> [Note] {
        guard let appGroupDefaults = UserDefaults(suiteName: "group.com.leafnotes.shared"),
              let data = appGroupDefaults.data(forKey: "latestNotes"),
              let notes = try? JSONDecoder().decode([Note].self, from: data) else {
            return []
        }

        return notes
    }
}
