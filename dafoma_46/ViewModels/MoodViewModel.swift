//
//  MoodViewModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation
import SwiftUI

class MoodViewModel: ObservableObject {
    @Published var moodEntries: [MoodEntry] = []
    @Published var selectedDate: Date = Date()
    
    private let dataService = DataService.shared
    
    init() {
        loadMoodEntries()
    }
    
    var todayEntry: MoodEntry? {
        let calendar = Calendar.current
        return moodEntries.first { entry in
            calendar.isDate(entry.date, inSameDayAs: Date())
        }
    }
    
    var hasEntryToday: Bool {
        return todayEntry != nil
    }
    
    var recentEntries: [MoodEntry] {
        return moodEntries.sorted { $0.date > $1.date }.prefix(7).map { $0 }
    }
    
    var analytics: MoodAnalytics {
        let last30Days = moodEntries.filter { entry in
            let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
            return entry.date >= thirtyDaysAgo
        }
        
        guard !last30Days.isEmpty else {
            return MoodAnalytics(
                averageMood: 0,
                moodTrend: .stable,
                mostCommonMood: .neutral,
                energyAverage: 0,
                stressAverage: 0,
                totalEntries: 0,
                streakDays: 0
            )
        }
        
        let averageMood = Double(last30Days.map { $0.mood.value }.reduce(0, +)) / Double(last30Days.count)
        let energyAverage = Double(last30Days.map { $0.energy }.reduce(0, +)) / Double(last30Days.count)
        let stressAverage = Double(last30Days.map { $0.stress }.reduce(0, +)) / Double(last30Days.count)
        
        // Calculate trend
        let recentWeek = last30Days.prefix(7).map { $0.mood.value }
        let previousWeek = last30Days.dropFirst(7).prefix(7).map { $0.mood.value }
        
        var trend: MoodTrend = .stable
        if !recentWeek.isEmpty && !previousWeek.isEmpty {
            let recentAvg = Double(recentWeek.reduce(0, +)) / Double(recentWeek.count)
            let previousAvg = Double(previousWeek.reduce(0, +)) / Double(previousWeek.count)
            
            if recentAvg > previousAvg + 0.5 {
                trend = .improving
            } else if recentAvg < previousAvg - 0.5 {
                trend = .declining
            }
        }
        
        // Most common mood
        let moodCounts = Dictionary(grouping: last30Days, by: { $0.mood })
        let mostCommonMood = moodCounts.max { $0.value.count < $1.value.count }?.key ?? .neutral
        
        // Calculate streak
        let streakDays = calculateCurrentStreak()
        
        return MoodAnalytics(
            averageMood: averageMood,
            moodTrend: trend,
            mostCommonMood: mostCommonMood,
            energyAverage: energyAverage,
            stressAverage: stressAverage,
            totalEntries: last30Days.count,
            streakDays: streakDays
        )
    }
    
    func addMoodEntry(_ entry: MoodEntry) {
        // Remove existing entry for today if any
        let calendar = Calendar.current
        moodEntries.removeAll { existingEntry in
            calendar.isDate(existingEntry.date, inSameDayAs: entry.date)
        }
        
        moodEntries.append(entry)
        saveMoodEntries()
    }
    
    func updateMoodEntry(_ entry: MoodEntry) {
        if let index = moodEntries.firstIndex(where: { $0.id == entry.id }) {
            moodEntries[index] = entry
            saveMoodEntries()
        }
    }
    
    func deleteMoodEntry(_ entry: MoodEntry) {
        moodEntries.removeAll { $0.id == entry.id }
        saveMoodEntries()
    }
    
    private func loadMoodEntries() {
        if let data = UserDefaults.standard.data(forKey: "saved_mood_entries"),
           let entries = try? JSONDecoder().decode([MoodEntry].self, from: data) {
            self.moodEntries = entries
        }
    }
    
    private func saveMoodEntries() {
        if let encoded = try? JSONEncoder().encode(moodEntries) {
            UserDefaults.standard.set(encoded, forKey: "saved_mood_entries")
        }
    }
    
    private func calculateCurrentStreak() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = Date()
        
        for _ in 0..<365 { // Check up to a year
            let hasEntry = moodEntries.contains { entry in
                calendar.isDate(entry.date, inSameDayAs: currentDate)
            }
            
            if hasEntry {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else {
                break
            }
        }
        
        return streak
    }
    
    func getMoodChartData() -> [(Date, Double)] {
        let last14Days = moodEntries
            .filter { entry in
                let fourteenDaysAgo = Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
                return entry.date >= fourteenDaysAgo
            }
            .sorted { $0.date < $1.date }
        
        return last14Days.map { ($0.date, Double($0.mood.value)) }
    }
    
    func getActivityInsights() -> [String: Int] {
        let recentEntries = moodEntries.filter { entry in
            let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
            return entry.date >= thirtyDaysAgo
        }
        
        var activityCounts: [String: Int] = [:]
        
        for entry in recentEntries {
            for activity in entry.activities {
                activityCounts[activity, default: 0] += 1
            }
        }
        
        return activityCounts
    }
}
