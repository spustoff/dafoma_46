//
//  HabitViewModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation
import SwiftUI

class HabitViewModel: ObservableObject {
    @Published var habits: [HabitModel] = []
    @Published var selectedCategory: HabitCategory? = nil
    @Published var showActiveOnly: Bool = true
    
    private let dataService = DataService.shared
    
    init() {
        loadHabits()
    }
    
    var filteredHabits: [HabitModel] {
        var filtered = habits
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        if showActiveOnly {
            filtered = filtered.filter { $0.isActive }
        }
        
        return filtered.sorted { habit1, habit2 in
            if habit1.isActive != habit2.isActive {
                return habit1.isActive
            }
            return habit1.currentStreak > habit2.currentStreak
        }
    }
    
    var todayCompletionRate: Double {
        let activeHabits = habits.filter { $0.isActive }
        guard !activeHabits.isEmpty else { return 0 }
        
        let completedToday = activeHabits.filter { $0.isCompletedToday }.count
        return Double(completedToday) / Double(activeHabits.count) * 100
    }
    
    var totalActiveHabits: Int {
        return habits.filter { $0.isActive }.count
    }
    
    var completedTodayCount: Int {
        return habits.filter { $0.isActive && $0.isCompletedToday }.count
    }
    
    func addHabit(_ habit: HabitModel) {
        habits.append(habit)
        saveHabits()
    }
    
    func updateHabit(_ habit: HabitModel) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
            saveHabits()
        }
    }
    
    func deleteHabit(_ habit: HabitModel) {
        habits.removeAll { $0.id == habit.id }
        saveHabits()
    }
    
    func toggleHabitCompletion(_ habit: HabitModel) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            if habits[index].isCompletedToday {
                habits[index].markIncomplete()
            } else {
                habits[index].markCompleted()
            }
            saveHabits()
        }
    }
    
    func toggleHabitActive(_ habit: HabitModel) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index].isActive.toggle()
            saveHabits()
        }
    }
    
    private func loadHabits() {
        if let data = UserDefaults.standard.data(forKey: "saved_habits"),
           let habits = try? JSONDecoder().decode([HabitModel].self, from: data) {
            self.habits = habits
        }
    }
    
    private func saveHabits() {
        if let encoded = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(encoded, forKey: "saved_habits")
        }
    }
    
    func getWeeklyProgress(for habit: HabitModel) -> [Bool] {
        let calendar = Calendar.current
        var weekProgress: [Bool] = []
        
        for i in 6..<0 { // Last 7 days
            let date = calendar.date(byAdding: .day, value: -i, to: Date()) ?? Date()
            let dateString = DateFormatter.habitDateFormatter.string(from: date)
            weekProgress.append(habit.completedDates.contains(dateString))
        }
        
        return weekProgress
    }
    
    func getBestPerformingHabit() -> HabitModel? {
        return habits.filter { $0.isActive }.max { $0.currentStreak < $1.currentStreak }
    }
}
