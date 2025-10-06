//
//  NoteViewModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation
import SwiftUI

class NoteViewModel: ObservableObject {
    @Published var notes: [NoteModel] = []
    @Published var searchText: String = ""
    @Published var selectedTags: Set<String> = []
    @Published var showFavoritesOnly: Bool = false
    
    private let dataService = DataService.shared
    
    init() {
        loadNotes()
    }
    
    var filteredNotes: [NoteModel] {
        var filtered = notes
        
        if !searchText.isEmpty {
            filtered = filtered.filter { note in
                note.title.localizedCaseInsensitiveContains(searchText) ||
                note.content.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        if !selectedTags.isEmpty {
            filtered = filtered.filter { note in
                !Set(note.tags).isDisjoint(with: selectedTags)
            }
        }
        
        if showFavoritesOnly {
            filtered = filtered.filter { $0.isFavorite }
        }
        
        return filtered.sorted { $0.modifiedDate > $1.modifiedDate }
    }
    
    var allTags: [String] {
        let allTags = notes.flatMap { $0.tags }
        return Array(Set(allTags)).sorted()
    }
    
    func addNote(_ note: NoteModel) {
        notes.append(note)
        saveNotes()
    }
    
    func updateNote(_ note: NoteModel) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
            saveNotes()
        }
    }
    
    func deleteNote(_ note: NoteModel) {
        notes.removeAll { $0.id == note.id }
        saveNotes()
    }
    
    func toggleNoteFavorite(_ note: NoteModel) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index].isFavorite.toggle()
            saveNotes()
        }
    }
    
    private func loadNotes() {
        notes = dataService.loadNotes()
    }
    
    private func saveNotes() {
        dataService.saveNotes(notes)
    }
    
    func shareNote(_ note: NoteModel) -> String {
        return """
        \(note.title)
        
        \(note.content)
        
        Created: \(DateFormatter.localizedString(from: note.createdDate, dateStyle: .medium, timeStyle: .short))
        """
    }
}

