//
//  NotesListView_watchOS.swift
//  LeafNotes watchOS
//
//  Notes list for watchOS with realtime sync
//

import SwiftUI

struct NotesListView_watchOS: View {
    @EnvironmentObject var notesService: NotesService
    @State private var showingNewNote = false

    var body: some View {
        NavigationStack {
            List {
                // Add Note Button
                Button {
                    showingNewNote = true
                } label: {
                    Label("New Note", systemImage: "plus.circle.fill")
                        .foregroundColor(LeafTheme.goldenSand)
                }

                // Notes List
                if notesService.notes.isEmpty {
                    Text("No notes yet")
                        .font(LeafTheme.roundedFont(size: 14))
                        .foregroundColor(LeafTheme.earthyGreen)
                        .padding()
                } else {
                    ForEach(notesService.notes.prefix(20)) { note in
                        NavigationLink {
                            NoteDetailView_watchOS(note: note)
                        } label: {
                            NoteRow_watchOS(note: note)
                        }
                    }
                }
            }
            .navigationTitle("Notes")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingNewNote) {
                NewNoteView_watchOS(isPresented: $showingNewNote)
            }
        }
    }
}

// MARK: - Note Row

struct NoteRow_watchOS: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(note.title)
                    .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                    .foregroundColor(LeafTheme.deepOlive)
                    .lineLimit(1)

                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 8))
                        .foregroundColor(LeafTheme.burntAmber)
                }
            }

            Text(note.snippet)
                .font(LeafTheme.roundedFont(size: 12))
                .foregroundColor(LeafTheme.earthyGreen)
                .lineLimit(2)

            Text(note.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(LeafTheme.roundedFont(size: 10))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NotesListView_watchOS()
        .environmentObject(NotesService())
}
