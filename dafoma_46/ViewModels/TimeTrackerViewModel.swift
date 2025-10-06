//
//  TimeTrackerViewModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation
import SwiftUI

class TimeTrackerViewModel: ObservableObject {
    @Published var timeEvents: [TimeEventModel] = []
    @Published var currentEvent: TimeEventModel?
    @Published var isTracking: Bool = false
    @Published var selectedDate: Date = Date()
    
    private let dataService = DataService.shared
    private var timer: Timer?
    
    init() {
        loadTimeEvents()
    }
    
    var todayEvents: [TimeEventModel] {
        let calendar = Calendar.current
        return timeEvents.filter { event in
            calendar.isDate(event.startTime, inSameDayAs: selectedDate)
        }.sorted { $0.startTime < $1.startTime }
    }
    
    var totalTimeToday: TimeInterval {
        todayEvents.reduce(0) { $0 + $1.duration }
    }
    
    var formattedTotalTime: String {
        let hours = Int(totalTimeToday) / 3600
        let minutes = Int(totalTimeToday) % 3600 / 60
        return String(format: "%02d:%02d", hours, minutes)
    }
    
    func startTracking(title: String, description: String = "", category: String = "Work") {
        stopCurrentTracking()
        
        var newEvent = TimeEventModel(title: title, description: description, category: category)
        newEvent.startTracking()
        
        currentEvent = newEvent
        isTracking = true
        
        startTimer()
    }
    
    func stopCurrentTracking() {
        guard var event = currentEvent else { return }
        
        event.stopTracking()
        timeEvents.append(event)
        
        currentEvent = nil
        isTracking = false
        
        stopTimer()
        saveTimeEvents()
    }
    
    func addTimeEvent(_ event: TimeEventModel) {
        timeEvents.append(event)
        saveTimeEvents()
    }
    
    func updateTimeEvent(_ event: TimeEventModel) {
        if let index = timeEvents.firstIndex(where: { $0.id == event.id }) {
            timeEvents[index] = event
            saveTimeEvents()
        }
    }
    
    func deleteTimeEvent(_ event: TimeEventModel) {
        timeEvents.removeAll { $0.id == event.id }
        saveTimeEvents()
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if var event = self.currentEvent {
                event.duration = Date().timeIntervalSince(event.startTime)
                self.currentEvent = event
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func loadTimeEvents() {
        timeEvents = dataService.loadTimeEvents()
    }
    
    private func saveTimeEvents() {
        dataService.saveTimeEvents(timeEvents)
    }
    
    func getWeeklyStats() -> [String: TimeInterval] {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start ?? selectedDate
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? selectedDate
        
        let weekEvents = timeEvents.filter { event in
            event.startTime >= weekStart && event.startTime < weekEnd
        }
        
        var stats: [String: TimeInterval] = [:]
        for event in weekEvents {
            stats[event.category, default: 0] += event.duration
        }
        
        return stats
    }
}

