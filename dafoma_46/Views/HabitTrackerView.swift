//
//  HabitTrackerView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct HabitTrackerView: View {
    @StateObject private var viewModel = HabitViewModel()
    @State private var showingAddHabit = false
    @State private var selectedHabit: HabitModel?
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Stats Overview
                statsOverviewView
                
                // Category Filter
                categoryFilterView
                
                // Habits List
                habitsListView
            }
        }
        .sheet(isPresented: $showingAddHabit) {
            AddHabitView(viewModel: viewModel)
        }
        .sheet(item: $selectedHabit) { habit in
            HabitDetailView(habit: habit, viewModel: viewModel)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Habit Tracker")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Build better habits daily")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Button(action: { showingAddHabit = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color(hex: "#fcc418"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var statsOverviewView: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Today",
                value: "\(viewModel.completedTodayCount)/\(viewModel.totalActiveHabits)",
                subtitle: "Completed",
                color: Color(hex: "#3cc45b")
            )
            
            StatCard(
                title: "Progress",
                value: "\(Int(viewModel.todayCompletionRate))%",
                subtitle: "Daily Goal",
                color: Color(hex: "#fcc418")
            )
            
            if let bestHabit = viewModel.getBestPerformingHabit() {
                StatCard(
                    title: "Best Streak",
                    value: "\(bestHabit.currentStreak)",
                    subtitle: "Days",
                    color: Color(hex: "#ff6b35")
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var categoryFilterView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryFilterButton(
                    title: "All",
                    isSelected: viewModel.selectedCategory == nil,
                    action: { viewModel.selectedCategory = nil }
                )
                
                ForEach(HabitCategory.allCases, id: \.self) { category in
                    CategoryFilterButton(
                        title: category.rawValue,
                        isSelected: viewModel.selectedCategory == category,
                        color: Color(hex: category.color),
                        action: { 
                            viewModel.selectedCategory = viewModel.selectedCategory == category ? nil : category
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
    }
    
    private var habitsListView: some View {
        ScrollView {
            if viewModel.filteredHabits.isEmpty {
                VStack(spacing: 20) {
                    Spacer()
                    
                    Image(systemName: "target")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No habits yet")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Tap the + button to create your first habit")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.4))
                        .multilineTextAlignment(.center)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 40)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.filteredHabits) { habit in
                        HabitRowView(
                            habit: habit,
                            onToggle: { viewModel.toggleHabitCompletion(habit) },
                            onTap: { selectedHabit = habit }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
    }
}

struct StatCard: View {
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
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    var color: Color = Color(hex: "#fcc418")
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? Color(hex: "#3e4464") : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? color : Color.white.opacity(0.1))
                )
        }
    }
}

struct HabitRowView: View {
    let habit: HabitModel
    let onToggle: () -> Void
    let onTap: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Category Icon
            Image(systemName: habit.category.icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: habit.category.color))
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(Color(hex: habit.category.color).opacity(0.2))
                )
            
            // Habit Info
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack {
                    Text("\(habit.currentStreak) day streak")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Spacer()
                    
                    Text("\(Int(habit.completionPercentage))% complete")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#fcc418"))
                }
            }
            
            Spacer()
            
            // Completion Button
            Button(action: onToggle) {
                Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(habit.isCompletedToday ? Color(hex: "#3cc45b") : .white.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
        .onTapGesture {
            onTap()
        }
    }
}

struct AddHabitView: View {
    @ObservedObject var viewModel: HabitViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var description = ""
    @State private var category = HabitCategory.health
    @State private var targetDays = 30
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea(.all)
                
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Habit Name")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        TextField("Enter habit name", text: $name)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description (Optional)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        ZStack(alignment: .topLeading) {
                            if description.isEmpty {
                                Text("Enter description")
                                    .foregroundColor(.white.opacity(0.5))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                            }
                            
                            TextEditor(text: $description)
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
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Picker("Category", selection: $category) {
                            ForEach(HabitCategory.allCases, id: \.self) { cat in
                                HStack {
                                    Image(systemName: cat.icon)
                                    Text(cat.rawValue)
                                }
                                .tag(cat)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .foregroundColor(Color(hex: "#fcc418"))
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Target Days: \(targetDays)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Slider(value: Binding(
                            get: { Double(targetDays) },
                            set: { targetDays = Int($0) }
                        ), in: 7...365, step: 1)
                        .accentColor(Color(hex: "#fcc418"))
                    }
                    
                    Spacer()
                    
                    Button(action: saveHabit) {
                        Text("Create Habit")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#3e4464"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: "#fcc418"))
                            )
                    }
                    .disabled(name.isEmpty)
                    .opacity(name.isEmpty ? 0.6 : 1.0)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
    
    private func saveHabit() {
        let newHabit = HabitModel(
            name: name,
            description: description,
            targetDays: targetDays,
            category: category
        )
        
        viewModel.addHabit(newHabit)
        presentationMode.wrappedValue.dismiss()
    }
}

struct HabitDetailView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea(.all)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Habit Header
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: habit.category.icon)
                                    .font(.system(size: 24))
                                    .foregroundColor(Color(hex: habit.category.color))
                                
                                Text(habit.name)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            if !habit.description.isEmpty {
                                Text(habit.description)
                                    .font(.system(size: 16))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        
                        // Progress Stats
                        VStack(spacing: 16) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Current Streak")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                    Text("\(habit.currentStreak) days")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color(hex: "#3cc45b"))
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing) {
                                    Text("Best Streak")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                    Text("\(habit.longestStreak) days")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color(hex: "#fcc418"))
                                }
                            }
                            
                            // Progress Bar
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Progress")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Spacer()
                                    
                                    Text("\(habit.completedDates.count)/\(habit.targetDays) days")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                
                                ProgressView(value: habit.completionPercentage, total: 100)
                                    .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#fcc418")))
                                    .scaleEffect(x: 1, y: 2, anchor: .center)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.1))
                        )
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("Habit Details")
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
    HabitTrackerView()
}
