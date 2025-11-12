//
//  NoteEditorView.swift
//  LeafNotes iOS
//
//  Note editor with Markdown preview toggle
//

import SwiftUI

struct NoteEditorView: View {
    @ObservedObject var viewModel: NotesViewModel
    @Binding var isPresented: Bool

    @State private var note: Note
    @State private var showingMarkdownPreview = false
    @State private var showingShareSheet = false

    init(note: Note, viewModel: NotesViewModel, isPresented: Binding<Bool>) {
        _note = State(initialValue: note)
        self.viewModel = viewModel
        self._isPresented = isPresented
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LeafTheme.cream
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Title Field
                    TextField("Title", text: $note.title)
                        .font(LeafTheme.roundedFont(size: 28, weight: .bold))
                        .foregroundColor(LeafTheme.deepOlive)
                        .padding()
                        .background(Color.clear)

                    Divider()
                        .background(LeafTheme.earthyGreen.opacity(0.2))

                    // Content Editor or Preview
                    if showingMarkdownPreview {
                        ScrollView {
                            Text(parseMarkdown(note.content))
                                .font(LeafTheme.roundedFont(size: 16))
                                .foregroundColor(LeafTheme.deepOlive)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        TextEditor(text: $note.content)
                            .font(LeafTheme.roundedFont(size: 16))
                            .foregroundColor(LeafTheme.deepOlive)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .padding()
                    }

                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(LeafTheme.earthyGreen)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Button {
                            showingMarkdownPreview.toggle()
                        } label: {
                            Image(systemName: showingMarkdownPreview ? "doc.text" : "eye")
                                .foregroundColor(LeafTheme.earthyGreen)
                        }

                        Button("Save") {
                            Task {
                                await viewModel.saveNote(note)
                                isPresented = false
                            }
                        }
                        .foregroundColor(LeafTheme.goldenSand)
                        .fontWeight(.semibold)
                    }
                }
            }
        }
    }

    // MARK: - Markdown Parser (Simple)

    private func parseMarkdown(_ text: String) -> String {
        // Basic markdown parsing
        var result = text

        // Headers
        result = result.replacingOccurrences(of: "### ", with: "")
        result = result.replacingOccurrences(of: "## ", with: "")
        result = result.replacingOccurrences(of: "# ", with: "")

        return result
    }
}

#Preview {
    NoteEditorView(
        note: Note.sampleNotes[0],
        viewModel: NotesViewModel(notesService: NotesService()),
        isPresented: .constant(true)
    )
}
