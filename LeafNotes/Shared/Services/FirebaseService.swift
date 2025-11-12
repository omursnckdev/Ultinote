//
//  FirebaseService.swift
//  LeafNotes
//
//  Firebase configuration and initialization
//

import Foundation
import Firebase
import FirebaseAuth
import FirebaseFirestore

class FirebaseService {
    static let shared = FirebaseService()

    private init() {
        configureFirebase()
    }

    private func configureFirebase() {
        // Configure Firebase
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        // Enable offline persistence for Firestore
        let settings = FirestoreSettings()
        settings.isPersistenceEnabled = true
        settings.cacheSizeBytes = FirestoreCacheSizeUnlimited

        Firestore.firestore().settings = settings
    }

    // MARK: - Firestore Reference

    var db: Firestore {
        return Firestore.firestore()
    }

    // MARK: - Collections

    func notesCollection(for userId: String) -> CollectionReference {
        return db.collection("users").document(userId).collection("notes")
    }

    func usersCollection() -> CollectionReference {
        return db.collection("users")
    }

    // MARK: - User Document

    func userDocument(for userId: String) -> DocumentReference {
        return usersCollection().document(userId)
    }
}
