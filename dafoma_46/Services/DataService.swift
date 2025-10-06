//
//  DataService.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation

class DataService: ObservableObject {
    static let shared = DataService()
    
    private let userDefaults = UserDefaults.standard
    private let tasksKey = "saved_tasks"
    private let notesKey = "saved_notes"
    private let timeEventsKey = "saved_time_events"
    
    private init() {}
    
    // MARK: - Task Management
    func saveTasks(_ tasks: [TaskModel]) {
        if let encoded = try? JSONEncoder().encode(tasks) {
            userDefaults.set(encoded, forKey: tasksKey)
        }
    }
    
    func loadTasks() -> [TaskModel] {
        guard let data = userDefaults.data(forKey: tasksKey),
              let tasks = try? JSONDecoder().decode([TaskModel].self, from: data) else {
            return []
        }
        return tasks
    }
    
    // MARK: - Note Management
    func saveNotes(_ notes: [NoteModel]) {
        if let encoded = try? JSONEncoder().encode(notes) {
            userDefaults.set(encoded, forKey: notesKey)
        }
    }
    
    func loadNotes() -> [NoteModel] {
        guard let data = userDefaults.data(forKey: notesKey),
              let notes = try? JSONDecoder().decode([NoteModel].self, from: data) else {
            return []
        }
        return notes
    }
    
    // MARK: - Time Event Management
    func saveTimeEvents(_ events: [TimeEventModel]) {
        if let encoded = try? JSONEncoder().encode(events) {
            userDefaults.set(encoded, forKey: timeEventsKey)
        }
    }
    
    func loadTimeEvents() -> [TimeEventModel] {
        guard let data = userDefaults.data(forKey: timeEventsKey),
              let events = try? JSONDecoder().decode([TimeEventModel].self, from: data) else {
            return []
        }
        return events
    }
    
    // MARK: - Reset Data (for Delete Account functionality)
    func resetAllData() {
        userDefaults.removeObject(forKey: tasksKey)
        userDefaults.removeObject(forKey: notesKey)
        userDefaults.removeObject(forKey: timeEventsKey)
        userDefaults.removeObject(forKey: "onboarding_completed")
        userDefaults.synchronize()
    }
}

