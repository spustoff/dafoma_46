//
//  MoodTrackerView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct MoodTrackerView: View {
    @StateObject private var viewModel = MoodViewModel()
    @State private var showingAddMood = false
    @State private var showingAnalytics = false
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Today's Mood Section
                todayMoodSection
                
                // Quick Analytics
                quickAnalyticsView
                
                // Recent Entries
                recentEntriesView
            }
        }
        .sheet(isPresented: $showingAddMood) {
            AddMoodView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingAnalytics) {
            MoodAnalyticsView(viewModel: viewModel)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Mood Tracker")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Track your emotional wellbeing")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Button(action: { showingAnalytics = true }) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#fcc418"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var todayMoodSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("How are you feeling today?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            if let todayEntry = viewModel.todayEntry {
                // Show today's mood
                HStack(spacing: 16) {
                    Text(todayEntry.mood.emoji)
                        .font(.system(size: 40))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(todayEntry.mood.rawValue)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        HStack {
                            Text("Energy: \(todayEntry.energy)/5")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                            
                            Text("Stress: \(todayEntry.stress)/5")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    Button("Update") {
                        showingAddMood = true
                    }
                    .foregroundColor(Color(hex: "#fcc418"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(hex: "#fcc418").opacity(0.2))
                    )
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                )
            } else {
                // Add mood button
                Button(action: { showingAddMood = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                        
                        Text("Log your mood")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(Color(hex: "#3e4464"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "#fcc418"))
                    )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var quickAnalyticsView: some View {
        let analytics = viewModel.analytics
        
        return VStack(spacing: 16) {
            HStack {
                Text("Quick Insights")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            HStack(spacing: 12) {
                InsightCard(
                    title: "Streak",
                    value: "\(analytics.streakDays)",
                    subtitle: "Days",
                    color: Color(hex: "#3cc45b")
                )
                
                InsightCard(
                    title: "Avg Mood",
                    value: String(format: "%.1f", analytics.averageMood),
                    subtitle: "Out of 5",
                    color: Color(hex: "#fcc418")
                )
                
                InsightCard(
                    title: "Entries",
                    value: "\(analytics.totalEntries)",
                    subtitle: "This month",
                    color: Color(hex: "#ff6b35")
                )
            }
            
            // Trend Message
            HStack {
                Text(analytics.moodTrend.description)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: analytics.moodTrend.color))
                
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
    
    private var recentEntriesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Entries")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ScrollView {
                if viewModel.recentEntries.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        
                        Image(systemName: "heart")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("No mood entries yet")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("Start tracking your mood to see insights")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.4))
                            .multilineTextAlignment(.center)
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.recentEntries) { entry in
                            MoodEntryRow(entry: entry)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct MoodEntryRow: View {
    let entry: MoodEntry
    
    var body: some View {
        HStack(spacing: 16) {
            Text(entry.mood.emoji)
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.mood.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
                
                HStack {
                    Text("Energy: \(entry.energy)")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Stress: \(entry.stress)")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            Spacer()
            
            Text(DateFormatter.localizedString(from: entry.date, dateStyle: .short, timeStyle: .none))
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct AddMoodView: View {
    @ObservedObject var viewModel: MoodViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedMood: MoodType = .neutral
    @State private var energy: Double = 3
    @State private var stress: Double = 3
    @State private var note = ""
    @State private var selectedActivities: Set<String> = []
    @State private var selectedWeather: WeatherType? = nil
    
    private let commonActivities = ["Work", "Exercise", "Social", "Reading", "Music", "Cooking", "Walking", "Gaming", "Shopping", "Cleaning"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Mood Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("How are you feeling?")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(MoodType.allCases, id: \.self) { mood in
                                    MoodButton(
                                        mood: mood,
                                        isSelected: selectedMood == mood,
                                        action: { selectedMood = mood }
                                    )
                                }
                            }
                        }
                        
                        // Energy Level
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Energy Level: \(Int(energy))/5")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Slider(value: $energy, in: 1...5, step: 1)
                                .accentColor(Color(hex: "#3cc45b"))
                        }
                        
                        // Stress Level
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Stress Level: \(Int(stress))/5")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Slider(value: $stress, in: 1...5, step: 1)
                                .accentColor(Color(hex: "#ff6b35"))
                        }
                        
                        // Activities
                        VStack(alignment: .leading, spacing: 12) {
                            Text("What did you do today?")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(commonActivities, id: \.self) { activity in
                                    ActivityButton(
                                        activity: activity,
                                        isSelected: selectedActivities.contains(activity),
                                        action: {
                                            if selectedActivities.contains(activity) {
                                                selectedActivities.remove(activity)
                                            } else {
                                                selectedActivities.insert(activity)
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        
                        // Note
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Note (Optional)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            ZStack(alignment: .topLeading) {
                                if note.isEmpty {
                                    Text("How was your day?")
                                        .foregroundColor(.white.opacity(0.5))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                }
                                
                                TextEditor(text: $note)
                                    .foregroundColor(.white)
                                    .background(Color.clear)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                            }
                            .frame(minHeight: 80)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                        
                        // Save Button
                        Button(action: saveMoodEntry) {
                            Text("Save Mood Entry")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#3e4464"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "#fcc418"))
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Log Mood")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
    
    private func saveMoodEntry() {
        let entry = MoodEntry(
            mood: selectedMood,
            energy: Int(energy),
            stress: Int(stress),
            note: note,
            activities: Array(selectedActivities),
            weather: selectedWeather
        )
        
        viewModel.addMoodEntry(entry)
        presentationMode.wrappedValue.dismiss()
    }
}

struct MoodButton: View {
    let mood: MoodType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.system(size: 24))
                
                Text(mood.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? Color(hex: "#3e4464") : .white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: mood.color) : Color.white.opacity(0.1))
            )
        }
    }
}

struct ActivityButton: View {
    let activity: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(activity)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? Color(hex: "#3e4464") : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color(hex: "#fcc418") : Color.white.opacity(0.1))
                )
        }
    }
}

struct MoodAnalyticsView: View {
    @ObservedObject var viewModel: MoodViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 24) {
                        let analytics = viewModel.analytics
                        
                        // Overview Stats
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Monthly Overview")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 16) {
                                StatCard(
                                    title: "Avg Mood",
                                    value: String(format: "%.1f", analytics.averageMood),
                                    subtitle: "Out of 5",
                                    color: Color(hex: "#fcc418")
                                )
                                
                                StatCard(
                                    title: "Entries",
                                    value: "\(analytics.totalEntries)",
                                    subtitle: "This month",
                                    color: Color(hex: "#3cc45b")
                                )
                            }
                            
                            HStack(spacing: 16) {
                                StatCard(
                                    title: "Energy",
                                    value: String(format: "%.1f", analytics.energyAverage),
                                    subtitle: "Average",
                                    color: Color(hex: "#3cc45b")
                                )
                                
                                StatCard(
                                    title: "Stress",
                                    value: String(format: "%.1f", analytics.stressAverage),
                                    subtitle: "Average",
                                    color: Color(hex: "#ff6b35")
                                )
                            }
                        }
                        
                        // Most Common Mood
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Most Common Mood")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            HStack {
                                Text(analytics.mostCommonMood.emoji)
                                    .font(.system(size: 32))
                                
                                Text(analytics.mostCommonMood.rawValue)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                Spacer()
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                        
                        // Trend
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Mood Trend")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text(analytics.moodTrend.description)
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: analytics.moodTrend.color))
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.1))
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Mood Analytics")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(Color(hex: "#fcc418"))
            )
        }
    }
}

#Preview {
    MoodTrackerView()
}
