//
//  NotesListView.swift
//  LeafNotes iOS
//
//  Main notes list with search and floating add button
//

import SwiftUI

struct NotesListView: View {
    @EnvironmentObject var notesService: NotesService
    @ObservedObject var viewModel: NotesViewModel
    @State private var showingEditor = false
    @Namespace private var animation

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LeafTheme.cream
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search Bar
                    SearchBar(text: $viewModel.searchQuery)
                        .padding()

                    // Notes List
                    if viewModel.filteredNotes.isEmpty && !notesService.isLoading {
                        EmptyStateView()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.filteredNotes) { note in
                                    NoteCard(note: note, viewModel: viewModel)
                                        .matchedGeometryEffect(id: note.id, in: animation)
                                        .onTapGesture {
                                            withAnimation(LeafTheme.springAnimation) {
                                                viewModel.selectedNote = note
                                                showingEditor = true
                                            }
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }

                // Floating Add Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            withAnimation(LeafTheme.springAnimation) {
                                viewModel.createNewNote()
                                showingEditor = true
                            }
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(
                                    Circle()
                                        .fill(LeafTheme.goldenSand)
                                        .shadow(color: LeafTheme.burntAmber.opacity(0.4), radius: 8, x: 0, y: 4)
                                )
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("My Notes")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingEditor) {
                if let note = viewModel.selectedNote {
                    NoteEditorView(note: note, viewModel: viewModel, isPresented: $showingEditor)
                }
            }
        }
    }
}

// MARK: - Search Bar

struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(LeafTheme.earthyGreen)

            TextField("Search notes...", text: $text)
                .font(LeafTheme.roundedFont(size: 16))

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(LeafTheme.earthyGreen)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: LeafTheme.earthyGreen.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

// MARK: - Note Card

struct NoteCard: View {
    let note: Note
    @ObservedObject var viewModel: NotesViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(note.title)
                            .font(LeafTheme.roundedFont(size: 18, weight: .semibold))
                            .foregroundColor(LeafTheme.deepOlive)
                            .lineLimit(1)

                        if note.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 12))
                                .foregroundColor(LeafTheme.burntAmber)
                        }

                        if note.isShared {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 12))
                                .foregroundColor(LeafTheme.earthyGreen)
                        }
                    }

                    Text(note.snippet)
                        .font(LeafTheme.roundedFont(size: 14, weight: .regular))
                        .foregroundColor(LeafTheme.earthyGreen)
                        .lineLimit(2)

                    // Tags Display
                    if !note.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(note.tags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(LeafTheme.roundedFont(size: 11, weight: .medium))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            Capsule()
                                                .fill(LeafTheme.earthyGreen.opacity(0.8))
                                        )
                                }
                            }
                        }
                    }
                }

                Spacer()

                Menu {
                    Button {
                        Task {
                            await viewModel.togglePin(note)
                        }
                    } label: {
                        Label(note.isPinned ? "Unpin" : "Pin", systemImage: "pin")
                    }

                    Button {
                        viewModel.showingShareSheet = true
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }

                    Divider()

                    Button(role: .destructive) {
                        viewModel.confirmDelete(note)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(LeafTheme.earthyGreen)
                        .padding(8)
                }
            }

            Text(note.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(LeafTheme.roundedFont(size: 12, weight: .regular))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
        }
        .padding()
        .glassyCard()
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "note.text")
                .font(.system(size: 80))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.5))

            Text("No Notes Yet")
                .font(LeafTheme.roundedFont(size: 24, weight: .semibold))
                .foregroundColor(LeafTheme.deepOlive)

            Text("Tap the + button to create your first note")
                .font(LeafTheme.roundedFont(size: 16))
                .foregroundColor(LeafTheme.earthyGreen)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    NotesListView(viewModel: NotesViewModel(notesService: NotesService()))
        .environmentObject(NotesService())
}
