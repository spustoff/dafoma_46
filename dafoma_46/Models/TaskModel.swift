//
//  TaskModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation

struct TaskModel: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var isCompleted: Bool
    var priority: TaskPriority
    var dueDate: Date?
    var createdDate: Date
    var category: String
    
    init(title: String, description: String = "", priority: TaskPriority = .medium, dueDate: Date? = nil, category: String = "General") {
        self.title = title
        self.description = description
        self.isCompleted = false
        self.priority = priority
        self.dueDate = dueDate
        self.createdDate = Date()
        self.category = category
    }
}

enum TaskPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var color: String {
        switch self {
        case .low:
            return "#3cc45b"
        case .medium:
            return "#fcc418"
        case .high:
            return "#ff6b35"
        case .urgent:
            return "#ff3333"
        }
    }
}

