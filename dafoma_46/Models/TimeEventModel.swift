//
//  TimeEventModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation

struct TimeEventModel: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval
    var category: String
    var isActive: Bool
    
    init(title: String, description: String = "", startTime: Date = Date(), category: String = "Work") {
        self.title = title
        self.description = description
        self.startTime = startTime
        self.endTime = nil
        self.duration = 0
        self.category = category
        self.isActive = false
    }
    
    mutating func startTracking() {
        self.startTime = Date()
        self.isActive = true
        self.endTime = nil
    }
    
    mutating func stopTracking() {
        if isActive {
            self.endTime = Date()
            self.duration = endTime?.timeIntervalSince(startTime) ?? 0
            self.isActive = false
        }
    }
    
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

enum TimeCategory: String, CaseIterable, Codable {
    case work = "Work"
    case personal = "Personal"
    case learning = "Learning"
    case exercise = "Exercise"
    case rest = "Break"
    
    var color: String {
        switch self {
        case .work:
            return "#3e4464"
        case .personal:
            return "#3cc45b"
        case .learning:
            return "#fcc418"
        case .exercise:
            return "#ff6b35"
        case .rest:
            return "#87ceeb"
        }
    }
}
