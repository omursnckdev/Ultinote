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
    @EnvironmentObject var foldersService: FoldersService

    @State private var note: Note
    @State private var showingMarkdownPreview = false
    @State private var showingShareSheet = false
    @State private var showingExportSheet = false
    @State private var showingFolderPicker = false
    @State private var newTag: String = ""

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

                    // Tags Section
                    VStack(alignment: .leading, spacing: 8) {
                        // Tag Input
                        HStack {
                            Image(systemName: "tag")
                                .foregroundColor(LeafTheme.earthyGreen)
                                .font(.system(size: 14))

                            TextField("Add tag", text: $newTag)
                                .font(LeafTheme.roundedFont(size: 14))
                                .foregroundColor(LeafTheme.deepOlive)
                                .onSubmit {
                                    addTag()
                                }

                            if !newTag.isEmpty {
                                Button {
                                    addTag()
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(LeafTheme.goldenSand)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)

                        // Tags Display
                        if !note.tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(note.tags, id: \.self) { tag in
                                        TagChip(tag: tag, onDelete: {
                                            removeTag(tag)
                                        })
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.vertical, 4)

                    Divider()
                        .background(LeafTheme.earthyGreen.opacity(0.2))

                    // Folder Selection
                    Button {
                        showingFolderPicker = true
                    } label: {
                        HStack {
                            Image(systemName: "folder")
                                .foregroundColor(LeafTheme.earthyGreen)
                                .font(.system(size: 14))

                            if let folderId = note.folderId,
                               let folder = foldersService.folders.first(where: { $0.id == folderId }) {
                                Text("\(folder.emoji) \(folder.name)")
                                    .font(LeafTheme.roundedFont(size: 14))
                                    .foregroundColor(LeafTheme.deepOlive)
                            } else {
                                Text("No folder")
                                    .font(LeafTheme.roundedFont(size: 14))
                                    .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundColor(LeafTheme.earthyGreen)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }

                    Divider()
                        .background(LeafTheme.earthyGreen.opacity(0.2))

                    // Content Editor or Preview
                    if showingMarkdownPreview {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(parseMarkdown(note.content))
                                    .font(LeafTheme.roundedFont(size: 16))
                                    .foregroundColor(LeafTheme.deepOlive)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Text("Preview Mode")
                                    .font(LeafTheme.roundedFont(size: 12, weight: .regular))
                                    .foregroundColor(LeafTheme.earthyGreen.opacity(0.7))
                                    .italic()
                                    .padding(.top, 8)
                            }
                            .padding()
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

                        Button {
                            showingExportSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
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
            .sheet(isPresented: $showingFolderPicker) {
                FolderPickerView(selectedFolderId: $note.folderId)
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportOptionsView(note: note)
            }
        }
    }

    // MARK: - Tag Management

    private func addTag() {
        let trimmedTag = newTag.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !trimmedTag.isEmpty && !note.tags.contains(trimmedTag) {
            note.tags.append(trimmedTag)
            newTag = ""
        }
    }

    private func removeTag(_ tag: String) {
        note.tags.removeAll { $0 == tag }
    }

    // MARK: - Markdown Parser (Enhanced)

    private func parseMarkdown(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)

        // Parse the text line by line for headers
        let lines = text.components(separatedBy: .newlines)
        var processedText = ""

        for line in lines {
            var processedLine = line

            // Headers
            if line.hasPrefix("### ") {
                processedLine = String(line.dropFirst(4))
                processedText += processedLine + "\n"
            } else if line.hasPrefix("## ") {
                processedLine = String(line.dropFirst(3))
                processedText += processedLine + "\n"
            } else if line.hasPrefix("# ") {
                processedLine = String(line.dropFirst(2))
                processedText += processedLine + "\n"
            } else {
                processedText += line + "\n"
            }
        }

        // Remove last newline
        if processedText.hasSuffix("\n") {
            processedText = String(processedText.dropLast())
        }

        // Parse bold **text**
        var result = processedText
        let boldPattern = "\\*\\*([^*]+)\\*\\*"
        result = result.replacingOccurrences(of: boldPattern, with: "$1", options: .regularExpression)

        // Parse italic *text*
        let italicPattern = "\\*([^*]+)\\*"
        result = result.replacingOccurrences(of: italicPattern, with: "$1", options: .regularExpression)

        // Parse inline code `code`
        let codePattern = "`([^`]+)`"
        result = result.replacingOccurrences(of: codePattern, with: "$1", options: .regularExpression)

        // Parse strikethrough ~~text~~
        let strikePattern = "~~([^~]+)~~"
        result = result.replacingOccurrences(of: strikePattern, with: "$1", options: .regularExpression)

        // Parse bullet lists
        result = result.replacingOccurrences(of: "^- ", with: "• ", options: .regularExpression, range: nil)
        result = result.replacingOccurrences(of: "\n- ", with: "\n• ", options: .regularExpression, range: nil)

        // Parse numbered lists
        let numberedPattern = "^(\\d+)\\. "
        result = result.replacingOccurrences(of: numberedPattern, with: "$1. ", options: .regularExpression, range: nil)

        attributedString = AttributedString(result)
        return attributedString
    }
}

// MARK: - Tag Chip Component

struct TagChip: View {
    let tag: String
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text("#\(tag)")
                .font(LeafTheme.roundedFont(size: 12, weight: .medium))
                .foregroundColor(.white)

            Button {
                onDelete()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(LeafTheme.earthyGreen)
        )
    }
}

// MARK: - Folder Picker View

struct FolderPickerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var foldersService: FoldersService
    @Binding var selectedFolderId: String?

    var body: some View {
        NavigationStack {
            ZStack {
                LeafTheme.cream
                    .ignoresSafeArea()

                List {
                    // No Folder Option
                    Button {
                        selectedFolderId = nil
                        dismiss()
                    } label: {
                        HStack {
                            Text("📝")
                                .font(.system(size: 24))

                            Text("No Folder")
                                .font(LeafTheme.roundedFont(size: 16))
                                .foregroundColor(LeafTheme.deepOlive)

                            Spacer()

                            if selectedFolderId == nil {
                                Image(systemName: "checkmark")
                                    .foregroundColor(LeafTheme.goldenSand)
                            }
                        }
                    }
                    .listRowBackground(Color.white)

                    // Folders
                    ForEach(foldersService.folders) { folder in
                        Button {
                            selectedFolderId = folder.id
                            dismiss()
                        } label: {
                            HStack {
                                Text(folder.emoji)
                                    .font(.system(size: 24))

                                Text(folder.name)
                                    .font(LeafTheme.roundedFont(size: 16))
                                    .foregroundColor(LeafTheme.deepOlive)

                                Spacer()

                                if selectedFolderId == folder.id {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(LeafTheme.goldenSand)
                                }
                            }
                        }
                        .listRowBackground(Color.white)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Choose Folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(LeafTheme.goldenSand)
                }
            }
        }
    }
}

// MARK: - Export Options View

struct ExportOptionsView: View {
    @Environment(\.dismiss) var dismiss
    let note: Note
    @State private var showingShareSheet = false
    @State private var shareItems: [Any] = []

    var body: some View {
        NavigationStack {
            ZStack {
                LeafTheme.cream
                    .ignoresSafeArea()

                List {
                    Section {
                        Button {
                            exportAsMarkdown()
                        } label: {
                            HStack {
                                Image(systemName: "doc.text")
                                    .foregroundColor(LeafTheme.earthyGreen)
                                    .frame(width: 24)

                                Text("Export as Markdown")
                                    .font(LeafTheme.roundedFont(size: 16))
                                    .foregroundColor(LeafTheme.deepOlive)
                            }
                        }
                        .listRowBackground(Color.white)

                        Button {
                            exportAsPDF()
                        } label: {
                            HStack {
                                Image(systemName: "doc.fill")
                                    .foregroundColor(LeafTheme.earthyGreen)
                                    .frame(width: 24)

                                Text("Export as PDF")
                                    .font(LeafTheme.roundedFont(size: 16))
                                    .foregroundColor(LeafTheme.deepOlive)
                            }
                        }
                        .listRowBackground(Color.white)

                        Button {
                            exportAsPlainText()
                        } label: {
                            HStack {
                                Image(systemName: "text.alignleft")
                                    .foregroundColor(LeafTheme.earthyGreen)
                                    .frame(width: 24)

                                Text("Export as Plain Text")
                                    .font(LeafTheme.roundedFont(size: 16))
                                    .foregroundColor(LeafTheme.deepOlive)
                            }
                        }
                        .listRowBackground(Color.white)
                    } header: {
                        Text("Export Formats")
                            .font(LeafTheme.roundedFont(size: 14))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Export Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(LeafTheme.goldenSand)
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if !shareItems.isEmpty {
                    ShareSheet(items: shareItems)
                }
            }
        }
    }

    private func exportAsMarkdown() {
        let markdown = ExportService.shared.exportToMarkdown(note)
        if let fileURL = ExportService.shared.saveToFile(markdown, fileName: note.title, fileExtension: "md") {
            shareItems = [fileURL]
            showingShareSheet = true
        }
    }

    private func exportAsPDF() {
        if let pdfData = ExportService.shared.exportToPDF(note),
           let fileURL = ExportService.shared.savePDFToFile(pdfData, fileName: note.title) {
            shareItems = [fileURL]
            showingShareSheet = true
        }
    }

    private func exportAsPlainText() {
        let text = ExportService.shared.exportToPlainText(note)
        if let fileURL = ExportService.shared.saveToFile(text, fileName: note.title, fileExtension: "txt") {
            shareItems = [fileURL]
            showingShareSheet = true
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No update needed
    }
}

#Preview {
    NoteEditorView(
        note: Note.sampleNotes[0],
        viewModel: NotesViewModel(notesService: NotesService()),
        isPresented: .constant(true)
    )
    .environmentObject(FoldersService())
}
