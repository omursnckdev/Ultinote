//
//  NewNoteView_watchOS.swift
//  LeafNotes watchOS
//
//  Create new note with dictation on watchOS
//

import SwiftUI

struct NewNoteView_watchOS: View {
    @EnvironmentObject var notesService: NotesService
    @Binding var isPresented: Bool

    @State private var title = ""
    @State private var content = ""
    @State private var showingTitleInput = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if showingTitleInput {
                    VStack(spacing: 12) {
                        Text("Note Title")
                            .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                            .foregroundColor(LeafTheme.deepOlive)

                        TextField("Title", text: $title)
                            .font(LeafTheme.roundedFont(size: 14))

                        Button("Next") {
                            showingTitleInput = false
                        }
                        .foregroundColor(LeafTheme.goldenSand)
                        .disabled(title.isEmpty)
                    }
                    .padding()
                } else {
                    VStack(spacing: 12) {
                        Text("Note Content")
                            .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                            .foregroundColor(LeafTheme.deepOlive)

                        TextField("Content", text: $content, axis: .vertical)
                            .font(LeafTheme.roundedFont(size: 14))
                            .lineLimit(5...10)

                        HStack {
                            Button("Back") {
                                showingTitleInput = true
                            }
                            .foregroundColor(LeafTheme.earthyGreen)

                            Spacer()

                            Button("Save") {
                                saveNote()
                            }
                            .foregroundColor(LeafTheme.goldenSand)
                            .disabled(content.isEmpty)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("New Note")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func saveNote() {
        let newNote = Note(
            title: title,
            content: content,
            timestamp: Date()
        )

        Task {
            do {
                try await notesService.createNote(newNote)
                isPresented = false
            } catch {
                print("Error creating note: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NewNoteView_watchOS(isPresented: .constant(true))
        .environmentObject(NotesService())
}
