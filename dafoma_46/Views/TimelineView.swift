//
//  TimelineView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct TimelineView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var timeTrackerViewModel = TimeTrackerViewModel()
    @State private var selectedDate = Date()
    @State private var showingTimeTracker = false
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Date Picker
                datePickerView
                
                // Timeline Content
                timelineContentView
            }
        }
        .sheet(isPresented: $showingTimeTracker) {
            TimeTrackerView(viewModel: timeTrackerViewModel)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Timeline")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(DateFormatter.localizedString(from: selectedDate, dateStyle: .full, timeStyle: .none))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Button(action: { showingTimeTracker = true }) {
                Image(systemName: "timer")
                    .font(.system(size: 28))
                    .foregroundColor(Color(hex: "#fcc418"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var datePickerView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(-7...7, id: \.self) { dayOffset in
                    let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date()) ?? Date()
                    let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    let isToday = Calendar.current.isDateInToday(date)
                    
                    VStack(spacing: 4) {
                        Text(DateFormatter.dayFormatter.string(from: date))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(isSelected ? Color(hex: "#3e4464") : .white.opacity(0.7))
                        
                        Text(DateFormatter.dateFormatter.string(from: date))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(isSelected ? Color(hex: "#3e4464") : .white)
                        
                        if isToday {
                            Circle()
                                .fill(isSelected ? Color(hex: "#3e4464") : Color(hex: "#fcc418"))
                                .frame(width: 4, height: 4)
                        }
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? Color(hex: "#fcc418") : Color.white.opacity(0.1))
                    )
                    .onTapGesture {
                        selectedDate = date
                        timeTrackerViewModel.selectedDate = date
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
    }
    
    private var timelineContentView: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Time Tracking Summary
                timeTrackingSummaryView
                
                // Timeline Events
                timelineEventsView
                
                // Tasks for the Day
                tasksForDayView
            }
            .padding(.bottom, 100)
        }
    }
    
    private var timeTrackingSummaryView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Time Tracking")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("Total: \(timeTrackerViewModel.formattedTotalTime)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#fcc418"))
            }
            
            // Current Tracking
            if timeTrackerViewModel.isTracking, let currentEvent = timeTrackerViewModel.currentEvent {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Currently Tracking")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(currentEvent.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text(currentEvent.formattedDuration)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(hex: "#3cc45b"))
                    }
                    
                    Spacer()
                    
                    Button("Stop") {
                        timeTrackerViewModel.stopCurrentTracking()
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.red.opacity(0.8))
                    )
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    private var timelineEventsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Time Events")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            if timeTrackerViewModel.todayEvents.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "clock")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No time events for this day")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(timeTrackerViewModel.todayEvents.enumerated()), id: \.element.id) { index, event in
                        TimelineEventRow(
                            event: event,
                            isLast: index == timeTrackerViewModel.todayEvents.count - 1
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.bottom, 20)
    }
    
    private var tasksForDayView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Tasks")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(dayTasks.filter { !$0.isCompleted }.count) active")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.horizontal, 20)
            
            if dayTasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No tasks for this day")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                VStack(spacing: 12) {
                    ForEach(dayTasks) { task in
                        TimelineTaskRow(
                            task: task,
                            onToggle: { taskViewModel.toggleTaskCompletion(task) }
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    private var dayTasks: [TaskModel] {
        let calendar = Calendar.current
        return taskViewModel.tasks.filter { task in
            if let dueDate = task.dueDate {
                return calendar.isDate(dueDate, inSameDayAs: selectedDate)
            }
            return calendar.isDate(task.createdDate, inSameDayAs: selectedDate)
        }.sorted { task1, task2 in
            if task1.isCompleted != task2.isCompleted {
                return !task1.isCompleted
            }
            return task1.priority.rawValue < task2.priority.rawValue
        }
    }
}

struct TimelineEventRow: View {
    let event: TimeEventModel
    let isLast: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Timeline Indicator
            VStack(spacing: 0) {
                Circle()
                    .fill(Color(hex: event.category == "Work" ? "#fcc418" : "#3cc45b"))
                    .frame(width: 12, height: 12)
                
                if !isLast {
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 2, height: 40)
                }
            }
            
            // Event Content
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(event.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(event.formattedDuration)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#fcc418"))
                }
                
                if !event.description.isEmpty {
                    Text(event.description)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
                
                HStack {
                    Text(DateFormatter.timeFormatter.string(from: event.startTime))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    if let endTime = event.endTime {
                        Text("- \(DateFormatter.timeFormatter.string(from: endTime))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Text(event.category)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: event.category == "Work" ? "#fcc418" : "#3cc45b"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(hex: event.category == "Work" ? "#fcc418" : "#3cc45b").opacity(0.2))
                        )
                }
            }
            .padding(.vertical, 8)
        }
    }
}

struct TimelineTaskRow: View {
    let task: TaskModel
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(task.isCompleted ? Color(hex: "#3cc45b") : .white.opacity(0.6))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .strikethrough(task.isCompleted)
                    .opacity(task.isCompleted ? 0.6 : 1.0)
                
                HStack {
                    Circle()
                        .fill(Color(hex: task.priority.color))
                        .frame(width: 6, height: 6)
                    
                    Text(task.priority.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: task.priority.color))
                    
                    if let dueDate = task.dueDate {
                        Spacer()
                        Text("Due: \(DateFormatter.localizedString(from: dueDate, dateStyle: .short, timeStyle: .none))")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct TimeTrackerView: View {
    @ObservedObject var viewModel: TimeTrackerViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var newTaskTitle = ""
    @State private var newTaskDescription = ""
    @State private var selectedCategory = "Work"
    
    private let categories = ["Work", "Personal", "Learning", "Exercise", "Break"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Current Tracking Status
                    if viewModel.isTracking {
                        currentTrackingView
                    } else {
                        startTrackingView
                    }
                    
                    // Weekly Stats
                    weeklyStatsView
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Time Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(Color(hex: "#fcc418"))
            )
        }
    }
    
    private var currentTrackingView: some View {
        VStack(spacing: 16) {
            Text("Currently Tracking")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            if let currentEvent = viewModel.currentEvent {
                VStack(spacing: 12) {
                    Text(currentEvent.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#fcc418"))
                    
                    Text(currentEvent.formattedDuration)
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Text(currentEvent.category)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.vertical, 20)
                
                Button("Stop Tracking") {
                    viewModel.stopCurrentTracking()
                }
                .foregroundColor(.white)
                .font(.system(size: 18, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.red.opacity(0.8))
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var startTrackingView: some View {
        VStack(spacing: 16) {
            Text("Start Time Tracking")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                TextField("Task title", text: $newTaskTitle)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.1))
                    )
                
                TextField("Description (optional)", text: $newTaskDescription)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.1))
                    )
                
                Picker("Category", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .colorMultiply(Color(hex: "#fcc418"))
            }
            
            Button("Start Tracking") {
                viewModel.startTracking(
                    title: newTaskTitle.isEmpty ? "Untitled Task" : newTaskTitle,
                    description: newTaskDescription,
                    category: selectedCategory
                )
                newTaskTitle = ""
                newTaskDescription = ""
            }
            .foregroundColor(Color(hex: "#3e4464"))
            .font(.system(size: 18, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "#3cc45b"))
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var weeklyStatsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("This Week")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            let weeklyStats = viewModel.getWeeklyStats()
            
            if weeklyStats.isEmpty {
                Text("No time tracked this week")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(Array(weeklyStats.keys.sorted()), id: \.self) { category in
                        let duration = weeklyStats[category] ?? 0
                        let hours = Int(duration) / 3600
                        let minutes = Int(duration) % 3600 / 60
                        
                        HStack {
                            Text(category)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text(String(format: "%02d:%02d", hours, minutes))
                                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                                .foregroundColor(Color(hex: "#fcc418"))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// Date Formatters
extension DateFormatter {
    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }()
    
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()
    
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}

#Preview {
    TimelineView()
}
