//
//  FolderListView.swift
//  LeafNotes iOS
//
//  Folder organization view
//

import SwiftUI

struct FolderListView: View {
    @EnvironmentObject var foldersService: FoldersService
    @EnvironmentObject var notesService: NotesService
    @EnvironmentObject var authService: AuthService
    @State private var showingCreateFolder = false
    @State private var selectedFolder: Folder?
    @State private var searchQuery: String = ""

    var filteredFolders: [Folder] {
        if searchQuery.isEmpty {
            return foldersService.folders
        } else {
            return foldersService.folders.filter { folder in
                folder.name.lowercased().contains(searchQuery.lowercased())
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LeafTheme.cream
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search Bar
                    SearchBar(text: $searchQuery)
                        .padding()

                    // All Notes Section (Unfiled)
                    NavigationLink(destination: FolderNotesView(folder: nil, notesService: notesService)) {
                        HStack {
                            Text("📝")
                                .font(.system(size: 32))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("All Notes")
                                    .font(LeafTheme.roundedFont(size: 18, weight: .semibold))
                                    .foregroundColor(LeafTheme.deepOlive)

                                Text("\(notesService.notes.count) notes")
                                    .font(LeafTheme.roundedFont(size: 14))
                                    .foregroundColor(LeafTheme.earthyGreen)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundColor(LeafTheme.earthyGreen)
                        }
                        .padding()
                        .glassyCard()
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                    // Folders List
                    if filteredFolders.isEmpty && !foldersService.isLoading {
                        EmptyFoldersView()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredFolders) { folder in
                                    NavigationLink(destination: FolderNotesView(folder: folder, notesService: notesService)) {
                                        FolderCard(folder: folder, notesService: notesService, onEdit: {
                                            selectedFolder = folder
                                        })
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
                            showingCreateFolder = true
                        } label: {
                            Image(systemName: "folder.badge.plus")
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
            .navigationTitle("Folders")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingCreateFolder) {
                if let userId = authService.currentUser?.uid {
                    FolderEditorView(folder: Folder(ownerId: userId), isPresented: $showingCreateFolder, foldersService: foldersService)
                }
            }
            .sheet(item: $selectedFolder) { folder in
                FolderEditorView(folder: folder, isPresented: .constant(true), foldersService: foldersService)
            }
        }
    }
}

// MARK: - Folder Card

struct FolderCard: View {
    let folder: Folder
    let notesService: NotesService
    let onEdit: () -> Void

    var notesCount: Int {
        notesService.notes.filter { $0.folderId == folder.id }.count
    }

    var body: some View {
        HStack {
            Text(folder.emoji)
                .font(.system(size: 32))

            VStack(alignment: .leading, spacing: 4) {
                Text(folder.name)
                    .font(LeafTheme.roundedFont(size: 18, weight: .semibold))
                    .foregroundColor(LeafTheme.deepOlive)

                Text("\(notesCount) notes")
                    .font(LeafTheme.roundedFont(size: 14))
                    .foregroundColor(LeafTheme.earthyGreen)
            }

            Spacer()

            Button {
                onEdit()
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(LeafTheme.earthyGreen)
                    .padding(8)
            }
        }
        .padding()
        .glassyCard()
    }
}

// MARK: - Empty Folders View

struct EmptyFoldersView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "folder")
                .font(.system(size: 80))
                .foregroundColor(LeafTheme.earthyGreen.opacity(0.5))

            Text("No Folders Yet")
                .font(LeafTheme.roundedFont(size: 24, weight: .semibold))
                .foregroundColor(LeafTheme.deepOlive)

            Text("Tap the + button to create your first folder")
                .font(LeafTheme.roundedFont(size: 16))
                .foregroundColor(LeafTheme.earthyGreen)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Folder Editor View

struct FolderEditorView: View {
    @Binding var isPresented: Bool
    @ObservedObject var foldersService: FoldersService
    @State private var folder: Folder
    @State private var isEditing: Bool

    private let emojis = ["📁", "💼", "🏠", "💡", "📚", "🎨", "🎵", "🎯", "⭐️", "❤️"]

    init(folder: Folder, isPresented: Binding<Bool>, foldersService: FoldersService) {
        _folder = State(initialValue: folder)
        _isPresented = isPresented
        self.foldersService = foldersService
        _isEditing = State(initialValue: folder.id != nil)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LeafTheme.cream
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    // Emoji Picker
                    VStack(spacing: 12) {
                        Text("Choose Icon")
                            .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                            .foregroundColor(LeafTheme.deepOlive)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                            ForEach(emojis, id: \.self) { emoji in
                                Button {
                                    folder.emoji = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 32))
                                        .frame(width: 50, height: 50)
                                        .background(
                                            Circle()
                                                .fill(folder.emoji == emoji ? LeafTheme.goldenSand.opacity(0.3) : Color.clear)
                                        )
                                }
                            }
                        }
                    }
                    .padding()
                    .glassyCard()

                    // Name Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Folder Name")
                            .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                            .foregroundColor(LeafTheme.deepOlive)

                        TextField("Enter folder name", text: $folder.name)
                            .font(LeafTheme.roundedFont(size: 18))
                            .foregroundColor(LeafTheme.deepOlive)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                            )
                    }
                    .padding()
                    .glassyCard()

                    Spacer()

                    // Delete Button (if editing)
                    if isEditing {
                        Button(role: .destructive) {
                            Task {
                                try? await foldersService.deleteFolder(folder)
                                isPresented = false
                            }
                        } label: {
                            Text("Delete Folder")
                                .font(LeafTheme.roundedFont(size: 16, weight: .semibold))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white)
                                )
                        }
                        .padding(.horizontal)
                    }
                }
                .padding()
            }
            .navigationTitle(isEditing ? "Edit Folder" : "New Folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(LeafTheme.earthyGreen)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            if isEditing {
                                try? await foldersService.updateFolder(folder)
                            } else {
                                try? await foldersService.createFolder(folder)
                            }
                            isPresented = false
                        }
                    }
                    .foregroundColor(LeafTheme.goldenSand)
                    .fontWeight(.semibold)
                    .disabled(folder.name.isEmpty)
                }
            }
        }
    }
}

// MARK: - Folder Notes View

struct FolderNotesView: View {
    let folder: Folder?
    @ObservedObject var notesService: NotesService
    @StateObject private var viewModel: NotesViewModel
    @State private var showingEditor = false

    init(folder: Folder?, notesService: NotesService) {
        self.folder = folder
        self.notesService = notesService
        _viewModel = StateObject(wrappedValue: NotesViewModel(notesService: notesService))
    }

    var filteredNotes: [Note] {
        if let folderId = folder?.id {
            return notesService.notes.filter { $0.folderId == folderId }
        } else {
            return notesService.notes.filter { $0.folderId == nil }
        }
    }

    var body: some View {
        ZStack {
            LeafTheme.cream
                .ignoresSafeArea()

            VStack(spacing: 0) {
                if filteredNotes.isEmpty {
                    EmptyStateView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredNotes) { note in
                                NoteCard(note: note, viewModel: viewModel)
                                    .onTapGesture {
                                        viewModel.selectedNote = note
                                        showingEditor = true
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
                        var newNote = Note(ownerId: notesService.notes.first?.ownerId ?? "")
                        newNote.folderId = folder?.id
                        viewModel.selectedNote = newNote
                        showingEditor = true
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
        .navigationTitle(folder?.name ?? "All Notes")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingEditor) {
            if let note = viewModel.selectedNote {
                NoteEditorView(note: note, viewModel: viewModel, isPresented: $showingEditor)
            }
        }
    }
}

#Preview {
    FolderListView()
        .environmentObject(FoldersService())
        .environmentObject(NotesService())
        .environmentObject(AuthService())
}
