//
//  Folder.swift
//  LeafNotes
//
//  Folder model for organizing notes
//

import Foundation
import FirebaseFirestore

struct Folder: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var name: String
    var ownerId: String
    var color: String
    var emoji: String
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case ownerId
        case color
        case emoji
        case createdAt
    }

    init(id: String? = nil,
         name: String = "",
         ownerId: String = "",
         color: String = "earthyGreen",
         emoji: String = "📁",
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.ownerId = ownerId
        self.color = color
        self.emoji = emoji
        self.createdAt = createdAt
    }

    // MARK: - Firestore Conversion

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "name": name,
            "ownerId": ownerId,
            "color": color,
            "emoji": emoji,
            "createdAt": Timestamp(date: createdAt)
        ]

        if let id = id {
            dict["id"] = id
        }

        return dict
    }

    static func fromDictionary(_ dict: [String: Any], id: String) -> Folder? {
        guard let name = dict["name"] as? String,
              let ownerId = dict["ownerId"] as? String else {
            return nil
        }

        let color = dict["color"] as? String ?? "earthyGreen"
        let emoji = dict["emoji"] as? String ?? "📁"
        let createdAt = (dict["createdAt"] as? Timestamp)?.dateValue() ?? Date()

        return Folder(
            id: id,
            name: name,
            ownerId: ownerId,
            color: color,
            emoji: emoji,
            createdAt: createdAt
        )
    }
}

// MARK: - Sample Data

extension Folder {
    static let sampleFolders: [Folder] = [
        Folder(
            id: "1",
            name: "Work",
            ownerId: "user123",
            color: "earthyGreen",
            emoji: "💼"
        ),
        Folder(
            id: "2",
            name: "Personal",
            ownerId: "user123",
            color: "goldenSand",
            emoji: "🏠"
        ),
        Folder(
            id: "3",
            name: "Ideas",
            ownerId: "user123",
            color: "burntAmber",
            emoji: "💡"
        )
    ]
}
