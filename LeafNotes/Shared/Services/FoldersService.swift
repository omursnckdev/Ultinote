//
//  FoldersService.swift
//  LeafNotes
//
//  Service for managing folders with real-time sync
//

import Foundation
import FirebaseFirestore
import Combine

@MainActor
class FoldersService: ObservableObject {
    @Published var folders: [Folder] = []
    @Published var isLoading = false

    private var listener: ListenerRegistration?
    private let db = Firestore.firestore()

    // MARK: - Listener Setup

    func startListening(for userId: String) {
        stopListening()
        isLoading = true

        listener = db.collection("users")
            .document(userId)
            .collection("folders")
            .order(by: "createdAt", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    print("Error fetching folders: \(error.localizedDescription)")
                    self.isLoading = false
                    return
                }

                guard let documents = snapshot?.documents else {
                    self.isLoading = false
                    return
                }

                self.folders = documents.compactMap { doc in
                    Folder.fromDictionary(doc.data(), id: doc.documentID)
                }

                self.isLoading = false
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - CRUD Operations

    func createFolder(_ folder: Folder) async throws {
        guard let userId = folder.ownerId.isEmpty ? nil : folder.ownerId else {
            throw NSError(domain: "FoldersService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid user ID"])
        }

        let folderData = folder.toDictionary()

        try await db.collection("users")
            .document(userId)
            .collection("folders")
            .addDocument(data: folderData)
    }

    func updateFolder(_ folder: Folder) async throws {
        guard let folderId = folder.id,
              let userId = folder.ownerId.isEmpty ? nil : folder.ownerId else {
            throw NSError(domain: "FoldersService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid folder or user ID"])
        }

        let folderData = folder.toDictionary()

        try await db.collection("users")
            .document(userId)
            .collection("folders")
            .document(folderId)
            .setData(folderData, merge: true)
    }

    func deleteFolder(_ folder: Folder) async throws {
        guard let folderId = folder.id,
              let userId = folder.ownerId.isEmpty ? nil : folder.ownerId else {
            throw NSError(domain: "FoldersService", code: 3, userInfo: [NSLocalizedDescriptionKey: "Invalid folder or user ID"])
        }

        try await db.collection("users")
            .document(userId)
            .collection("folders")
            .document(folderId)
            .delete()
    }

    // MARK: - Query Operations

    func getFolderById(_ folderId: String, userId: String) async throws -> Folder? {
        let document = try await db.collection("users")
            .document(userId)
            .collection("folders")
            .document(folderId)
            .getDocument()

        guard let data = document.data() else {
            return nil
        }

        return Folder.fromDictionary(data, id: document.documentID)
    }
}
