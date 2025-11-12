//
//  User.swift
//  LeafNotes
//
//  User profile model
//

import Foundation
import FirebaseFirestore

struct UserProfile: Identifiable, Codable {
    @DocumentID var id: String?
    var email: String
    var displayName: String
    var photoURL: String?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case displayName
        case photoURL
        case createdAt
    }

    init(id: String? = nil,
         email: String,
         displayName: String,
         photoURL: String? = nil,
         createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.photoURL = photoURL
        self.createdAt = createdAt
    }

    // MARK: - Firestore Conversion

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "email": email,
            "displayName": displayName,
            "createdAt": Timestamp(date: createdAt)
        ]

        if let photoURL = photoURL {
            dict["photoURL"] = photoURL
        }

        if let id = id {
            dict["id"] = id
        }

        return dict
    }

    static func fromDictionary(_ dict: [String: Any], id: String) -> UserProfile? {
        guard let email = dict["email"] as? String,
              let displayName = dict["displayName"] as? String else {
            return nil
        }

        let photoURL = dict["photoURL"] as? String
        let createdAt = (dict["createdAt"] as? Timestamp)?.dateValue() ?? Date()

        return UserProfile(
            id: id,
            email: email,
            displayName: displayName,
            photoURL: photoURL,
            createdAt: createdAt
        )
    }
}
