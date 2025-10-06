//
//  NoteModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation

struct NoteModel: Identifiable, Codable {
    let id = UUID()
    var title: String
    var content: String
    var createdDate: Date
    var modifiedDate: Date
    var tags: [String]
    var isFavorite: Bool
    
    init(title: String, content: String = "", tags: [String] = []) {
        self.title = title
        self.content = content
        self.createdDate = Date()
        self.modifiedDate = Date()
        self.tags = tags
        self.isFavorite = false
    }
    
    mutating func updateContent(_ newContent: String) {
        self.content = newContent
        self.modifiedDate = Date()
    }
    
    mutating func updateTitle(_ newTitle: String) {
        self.title = newTitle
        self.modifiedDate = Date()
    }
}

