//
//  NoteDetailView_watchOS.swift
//  LeafNotes watchOS
//
//  Note detail view for watchOS
//

import SwiftUI

struct NoteDetailView_watchOS: View {
    let note: Note

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(note.title)
                    .font(LeafTheme.roundedFont(size: 18, weight: .bold))
                    .foregroundColor(LeafTheme.deepOlive)

                Divider()
                    .background(LeafTheme.earthyGreen.opacity(0.3))

                Text(note.content)
                    .font(LeafTheme.roundedFont(size: 14))
                    .foregroundColor(LeafTheme.deepOlive)

                Spacer(minLength: 20)

                Text(note.timestamp.formatted())
                    .font(LeafTheme.roundedFont(size: 10))
                    .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
            }
            .padding()
        }
        .navigationTitle("Note")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        NoteDetailView_watchOS(note: Note.sampleNotes[0])
    }
}
