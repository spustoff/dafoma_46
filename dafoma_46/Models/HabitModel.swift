//
//  HabitModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation

struct HabitModel: Identifiable, Codable {
    let id = UUID()
    var name: String
    var description: String
    var targetDays: Int
    var currentStreak: Int
    var longestStreak: Int
    var completedDates: [String] // Format: "yyyy-MM-dd"
    var createdDate: Date
    var category: HabitCategory
    var reminderTime: Date?
    var isActive: Bool
    
    init(name: String, description: String = "", targetDays: Int = 30, category: HabitCategory = .health) {
        self.name = name
        self.description = description
        self.targetDays = targetDays
        self.currentStreak = 0
        self.longestStreak = 0
        self.completedDates = []
        self.createdDate = Date()
        self.category = category
        self.reminderTime = nil
        self.isActive = true
    }
    
    var completionPercentage: Double {
        return Double(completedDates.count) / Double(targetDays) * 100
    }
    
    var isCompletedToday: Bool {
        let today = DateFormatter.habitDateFormatter.string(from: Date())
        return completedDates.contains(today)
    }
    
    mutating func markCompleted() {
        let today = DateFormatter.habitDateFormatter.string(from: Date())
        if !completedDates.contains(today) {
            completedDates.append(today)
            updateStreak()
        }
    }
    
    mutating func markIncomplete() {
        let today = DateFormatter.habitDateFormatter.string(from: Date())
        if let index = completedDates.firstIndex(of: today) {
            completedDates.remove(at: index)
            updateStreak()
        }
    }
    
    private mutating func updateStreak() {
        currentStreak = calculateCurrentStreak()
        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }
    }
    
    private func calculateCurrentStreak() -> Int {
        let calendar = Calendar.current
        let today = Date()
        var streak = 0
        
        for i in 0..<365 { // Check last 365 days
            let date = calendar.date(byAdding: .day, value: -i, to: today) ?? today
            let dateString = DateFormatter.habitDateFormatter.string(from: date)
            
            if completedDates.contains(dateString) {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }
}

enum HabitCategory: String, CaseIterable, Codable {
    case health = "Health"
    case fitness = "Fitness"
    case learning = "Learning"
    case productivity = "Productivity"
    case mindfulness = "Mindfulness"
    case social = "Social"
    case creative = "Creative"
    case other = "Other"
    
    var color: String {
        switch self {
        case .health:
            return "#3cc45b"
        case .fitness:
            return "#ff6b35"
        case .learning:
            return "#fcc418"
        case .productivity:
            return "#3e4464"
        case .mindfulness:
            return "#87ceeb"
        case .social:
            return "#ff69b4"
        case .creative:
            return "#9370db"
        case .other:
            return "#708090"
        }
    }
    
    var icon: String {
        switch self {
        case .health:
            return "heart.fill"
        case .fitness:
            return "figure.run"
        case .learning:
            return "book.fill"
        case .productivity:
            return "briefcase.fill"
        case .mindfulness:
            return "leaf.fill"
        case .social:
            return "person.2.fill"
        case .creative:
            return "paintbrush.fill"
        case .other:
            return "star.fill"
        }
    }
}

extension DateFormatter {
    static let habitDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
