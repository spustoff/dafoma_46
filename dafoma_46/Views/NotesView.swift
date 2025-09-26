//
//  NotesView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct NotesView: View {
    @StateObject private var viewModel = NoteViewModel()
    @State private var showingAddNote = false
    @State private var selectedNote: NoteModel?
    @State private var showingShareSheet = false
    @State private var shareText = ""
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Search and Filters
                searchAndFiltersView
                
                // Notes Grid
                notesGridView
            }
        }
        .sheet(isPresented: $showingAddNote) {
            AddNoteView(viewModel: viewModel)
        }
        .sheet(item: $selectedNote) { note in
            NoteDetailView(note: note, viewModel: viewModel)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [shareText])
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Notes")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(viewModel.filteredNotes.count) notes")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Button(action: { showingAddNote = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color(hex: "#fcc418"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var searchAndFiltersView: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search notes...", text: $viewModel.searchText)
                    .foregroundColor(.white)
                    .accentColor(Color(hex: "#fcc418"))
                
                if !viewModel.searchText.isEmpty {
                    Button(action: { viewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
            )
            
            // Filter Buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterButton(
                        title: "All Notes",
                        isSelected: !viewModel.showFavoritesOnly,
                        action: { viewModel.showFavoritesOnly = false }
                    )
                    
                    FilterButton(
                        title: "Favorites",
                        isSelected: viewModel.showFavoritesOnly,
                        color: Color(hex: "#3cc45b"),
                        action: { viewModel.showFavoritesOnly = true }
                    )
                    
                    ForEach(viewModel.allTags.prefix(5), id: \.self) { tag in
                        FilterButton(
                            title: "#\(tag)",
                            isSelected: viewModel.selectedTags.contains(tag),
                            color: Color(hex: "#fcc418"),
                            action: {
                                if viewModel.selectedTags.contains(tag) {
                                    viewModel.selectedTags.remove(tag)
                                } else {
                                    viewModel.selectedTags.insert(tag)
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var notesGridView: some View {
        ScrollView {
            if viewModel.filteredNotes.isEmpty {
                VStack(spacing: 20) {
                    Spacer()
                    
                    Image(systemName: "doc.text")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No notes yet")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Tap the + button to create your first note")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.4))
                        .multilineTextAlignment(.center)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 40)
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(viewModel.filteredNotes) { note in
                        NoteCardView(
                            note: note,
                            onTap: { selectedNote = note },
                            onFavorite: { viewModel.toggleNoteFavorite(note) },
                            onShare: {
                                shareText = viewModel.shareNote(note)
                                showingShareSheet = true
                            },
                            onDelete: { viewModel.deleteNote(note) }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
    }
}

struct NoteCardView: View {
    let note: NoteModel
    let onTap: () -> Void
    let onFavorite: () -> Void
    let onShare: () -> Void
    let onDelete: () -> Void
    
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with favorite button
            HStack {
                Text(note.title.isEmpty ? "Untitled" : note.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Spacer()
                
                Button(action: onFavorite) {
                    Image(systemName: note.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 14))
                        .foregroundColor(note.isFavorite ? Color(hex: "#3cc45b") : .white.opacity(0.6))
                }
            }
            
            // Content Preview
            if !note.content.isEmpty {
                Text(note.content)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
            
            // Footer with tags and date
            VStack(alignment: .leading, spacing: 8) {
                if !note.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(note.tags.prefix(3), id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(Color(hex: "#fcc418"))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color(hex: "#fcc418").opacity(0.2))
                                    )
                            }
                        }
                    }
                }
                
                Text(DateFormatter.localizedString(from: note.modifiedDate, dateStyle: .short, timeStyle: .none))
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding(16)
        .frame(height: 160)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
        .onTapGesture {
            onTap()
        }
        .contextMenu {
            Button(action: onShare) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            
            Button(action: onFavorite) {
                Label(note.isFavorite ? "Remove from Favorites" : "Add to Favorites", 
                      systemImage: note.isFavorite ? "heart.slash" : "heart")
            }
            
            Button(action: { showingDeleteAlert = true }) {
                Label("Delete", systemImage: "trash")
            }
        }
        .alert("Delete Note", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this note?")
        }
    }
}

struct AddNoteView: View {
    @ObservedObject var viewModel: NoteViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var content = ""
    @State private var tagInput = ""
    @State private var tags: [String] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Title Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Note Title")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        TextField("Enter note title", text: $title)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    
                    // Content Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Content")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ZStack(alignment: .topLeading) {
                            if content.isEmpty {
                                Text("Write your note here...")
                                    .foregroundColor(.white.opacity(0.5))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                            }
                            
                            TextEditor(text: $content)
                                .foregroundColor(.white)
                                .background(Color.clear)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                        .frame(minHeight: 120)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                    
                    // Tags Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tags")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        HStack {
                            TextField("Add tag", text: $tagInput)
                                .foregroundColor(.white)
                                .onSubmit {
                                    addTag()
                                }
                            
                            Button("Add", action: addTag)
                                .foregroundColor(Color(hex: "#fcc418"))
                                .disabled(tagInput.isEmpty)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.1))
                        )
                        
                        // Tags Display
                        if !tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(tags, id: \.self) { tag in
                                        HStack(spacing: 4) {
                                            Text("#\(tag)")
                                                .font(.system(size: 12, weight: .medium))
                                                .foregroundColor(Color(hex: "#3e4464"))
                                            
                                            Button(action: { removeTag(tag) }) {
                                                Image(systemName: "xmark")
                                                    .font(.system(size: 10))
                                                    .foregroundColor(Color(hex: "#3e4464"))
                                            }
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(Color(hex: "#fcc418"))
                                        )
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Save Button
                    Button(action: saveNote) {
                        Text("Save Note")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#3e4464"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: "#fcc418"))
                            )
                    }
                    .disabled(title.isEmpty && content.isEmpty)
                    .opacity((title.isEmpty && content.isEmpty) ? 0.6 : 1.0)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("New Note")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
    
    private func addTag() {
        let trimmedTag = tagInput.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTag.isEmpty && !tags.contains(trimmedTag) {
            tags.append(trimmedTag)
            tagInput = ""
        }
    }
    
    private func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }
    
    private func saveNote() {
        let noteTitle = title.isEmpty ? "Untitled" : title
        let newNote = NoteModel(title: noteTitle, content: content, tags: tags)
        
        viewModel.addNote(newNote)
        presentationMode.wrappedValue.dismiss()
    }
}

struct NoteDetailView: View {
    let note: NoteModel
    @ObservedObject var viewModel: NoteViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var isEditing = false
    @State private var editedTitle: String
    @State private var editedContent: String
    @State private var showingShareSheet = false
    
    init(note: NoteModel, viewModel: NoteViewModel) {
        self.note = note
        self.viewModel = viewModel
        self._editedTitle = State(initialValue: note.title)
        self._editedContent = State(initialValue: note.content)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if isEditing {
                            // Edit Mode
                            VStack(alignment: .leading, spacing: 16) {
                                TextField("Note title", text: $editedTitle)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white.opacity(0.1))
                                    )
                                
                                ZStack(alignment: .topLeading) {
                                    if editedContent.isEmpty {
                                        Text("Note content")
                                            .font(.system(size: 16))
                                            .foregroundColor(.white.opacity(0.5))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                    }
                                    
                                    TextEditor(text: $editedContent)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                        .background(Color.clear)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                }
                                .frame(minHeight: 200)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.1))
                                )
                            }
                        } else {
                            // View Mode
                            VStack(alignment: .leading, spacing: 16) {
                                Text(note.title)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text(note.content)
                                    .font(.system(size: 16))
                                    .foregroundColor(.white.opacity(0.8))
                                    .lineSpacing(4)
                            }
                        }
                        
                        // Tags
                        if !note.tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(note.tags, id: \.self) { tag in
                                        Text("#\(tag)")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(Color(hex: "#fcc418"))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(Color(hex: "#fcc418").opacity(0.2))
                                            )
                                    }
                                }
                            }
                        }
                        
                        // Metadata
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Created: \(DateFormatter.localizedString(from: note.createdDate, dateStyle: .medium, timeStyle: .short))")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                            
                            Text("Modified: \(DateFormatter.localizedString(from: note.modifiedDate, dateStyle: .medium, timeStyle: .short))")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("Note")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Close") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white),
                
                trailing: HStack {
                    if isEditing {
                        Button("Save") {
                            saveChanges()
                        }
                        .foregroundColor(Color(hex: "#3cc45b"))
                    } else {
                        Button("Edit") {
                            isEditing = true
                        }
                        .foregroundColor(Color(hex: "#fcc418"))
                    }
                    
                    Button(action: {
                        showingShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.white)
                    }
                }
            )
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [viewModel.shareNote(note)])
        }
    }
    
    private func saveChanges() {
        var updatedNote = note
        updatedNote.updateTitle(editedTitle)
        updatedNote.updateContent(editedContent)
        
        viewModel.updateNote(updatedNote)
        isEditing = false
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NotesView()
}
