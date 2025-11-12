//
//  Note.swift
//  LeafNotes
//
//  Note model with Firestore integration
//

import Foundation
import FirebaseFirestore

struct Note: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var title: String
    var content: String
    var ownerId: String
    var sharedWith: [String]
    var timestamp: Date
    var isPinned: Bool
    var tags: [String]
    var folderId: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case content
        case ownerId
        case sharedWith
        case timestamp
        case isPinned
        case tags
        case folderId
    }

    init(id: String? = nil,
         title: String = "",
         content: String = "",
         ownerId: String = "",
         sharedWith: [String] = [],
         timestamp: Date = Date(),
         isPinned: Bool = false,
         tags: [String] = [],
         folderId: String? = nil) {
        self.id = id
        self.title = title
        self.content = content
        self.ownerId = ownerId
        self.sharedWith = sharedWith
        self.timestamp = timestamp
        self.isPinned = isPinned
        self.tags = tags
        self.folderId = folderId
    }

    // MARK: - Computed Properties

    var snippet: String {
        let cleanContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanContent.count > 100 {
            return String(cleanContent.prefix(100)) + "..."
        }
        return cleanContent
    }

    var isEmpty: Bool {
        return title.isEmpty && content.isEmpty
    }

    var isShared: Bool {
        return !sharedWith.isEmpty
    }

    // MARK: - Firestore Conversion

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "title": title,
            "content": content,
            "ownerId": ownerId,
            "sharedWith": sharedWith,
            "timestamp": Timestamp(date: timestamp),
            "isPinned": isPinned,
            "tags": tags
        ]

        if let id = id {
            dict["id"] = id
        }

        if let folderId = folderId {
            dict["folderId"] = folderId
        }

        return dict
    }

    static func fromDictionary(_ dict: [String: Any], id: String) -> Note? {
        guard let title = dict["title"] as? String,
              let content = dict["content"] as? String,
              let ownerId = dict["ownerId"] as? String else {
            return nil
        }

        let sharedWith = dict["sharedWith"] as? [String] ?? []
        let timestamp = (dict["timestamp"] as? Timestamp)?.dateValue() ?? Date()
        let isPinned = dict["isPinned"] as? Bool ?? false
        let tags = dict["tags"] as? [String] ?? []
        let folderId = dict["folderId"] as? String

        return Note(
            id: id,
            title: title,
            content: content,
            ownerId: ownerId,
            sharedWith: sharedWith,
            timestamp: timestamp,
            isPinned: isPinned,
            tags: tags,
            folderId: folderId
        )
    }
}

// MARK: - Sample Data

extension Note {
    static let sampleNotes: [Note] = [
        Note(
            id: "1",
            title: "Welcome to LeafNotes",
            content: "This is your first note! Start typing to create beautiful notes.",
            ownerId: "user123",
            timestamp: Date(),
            isPinned: true,
            tags: ["welcome"]
        ),
        Note(
            id: "2",
            title: "Grocery List",
            content: "- Milk\n- Bread\n- Eggs\n- Olive oil",
            ownerId: "user123",
            timestamp: Date().addingTimeInterval(-3600),
            tags: ["shopping"]
        ),
        Note(
            id: "3",
            title: "Meeting Notes",
            content: "Discussed project timeline and deliverables for Q4.",
            ownerId: "user123",
            sharedWith: ["user456"],
            timestamp: Date().addingTimeInterval(-7200),
            tags: ["work"]
        )
    ]
}
