//
//  TaskView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct TaskView: View {
    @StateObject private var viewModel = TaskViewModel()
    @State private var showingAddTask = false
    @State private var showingFilters = false
    @State private var selectedTask: TaskModel?
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Search and Filters
                searchAndFiltersView
                
                // Task List
                taskListView
            }
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView(viewModel: viewModel)
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task, viewModel: viewModel)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Tasks")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(viewModel.filteredTasks.filter { !$0.isCompleted }.count) active tasks")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Button(action: { showingAddTask = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color(hex: "#fcc418"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var searchAndFiltersView: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search tasks...", text: $viewModel.searchText)
                    .foregroundColor(.white)
                    .accentColor(Color(hex: "#fcc418"))
                
                if !viewModel.searchText.isEmpty {
                    Button(action: { viewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
            )
            
            // Filter Buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterButton(
                        title: "All",
                        isSelected: viewModel.selectedPriority == nil,
                        action: { viewModel.selectedPriority = nil }
                    )
                    
                    ForEach(TaskPriority.allCases, id: \.self) { priority in
                        FilterButton(
                            title: priority.rawValue,
                            isSelected: viewModel.selectedPriority == priority,
                            color: Color(hex: priority.color),
                            action: { 
                                viewModel.selectedPriority = viewModel.selectedPriority == priority ? nil : priority
                            }
                        )
                    }
                    
                    FilterButton(
                        title: viewModel.showCompleted ? "Hide Completed" : "Show Completed",
                        isSelected: false,
                        action: { viewModel.showCompleted.toggle() }
                    )
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var taskListView: some View {
        ScrollView {
            if viewModel.filteredTasks.isEmpty {
                VStack(spacing: 20) {
                    Spacer()
                    
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.3))
                    
                    Text("No tasks yet")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Tap the + button to create your first task")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.4))
                        .multilineTextAlignment(.center)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 40)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.filteredTasks) { task in
                        TaskRowView(
                            task: task,
                            onToggle: { viewModel.toggleTaskCompletion(task) },
                            onTap: { selectedTask = task },
                            onDelete: { viewModel.deleteTask(task) }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
    }
}

struct TaskRowView: View {
    let task: TaskModel
    let onToggle: () -> Void
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @State private var dragOffset: CGSize = .zero
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Completion Button
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(task.isCompleted ? Color(hex: "#3cc45b") : .white.opacity(0.6))
            }
            
            // Task Content
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .strikethrough(task.isCompleted)
                    .opacity(task.isCompleted ? 0.6 : 1.0)
                
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                        .opacity(task.isCompleted ? 0.6 : 1.0)
                }
                
                HStack {
                    // Priority Indicator
                    Circle()
                        .fill(Color(hex: task.priority.color))
                        .frame(width: 8, height: 8)
                    
                    Text(task.priority.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: task.priority.color))
                    
                    if let dueDate = task.dueDate {
                        Spacer()
                        Text(DateFormatter.localizedString(from: dueDate, dateStyle: .short, timeStyle: .none))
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
        .offset(x: dragOffset.width)
        .scaleEffect(1.0 - abs(dragOffset.width) / 1000.0)
        .opacity(1.0 - abs(dragOffset.width) / 500.0)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation
                }
                .onEnded { value in
                    if abs(value.translation.width) > 100 {
                        if value.translation.width > 0 {
                            // Swipe right - complete task
                            onToggle()
                        } else {
                            // Swipe left - delete task
                            showingDeleteConfirmation = true
                        }
                    }
                    
                    withAnimation(.spring()) {
                        dragOffset = .zero
                    }
                }
        )
        .onTapGesture {
            onTap()
        }
        .alert("Delete Task", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this task?")
        }
    }
}

struct FilterButton: View {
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

struct AddTaskView: View {
    @ObservedObject var viewModel: TaskViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var description = ""
    @State private var priority = TaskPriority.medium
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var category = "General"
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Title Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Task Title")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        TextField("Enter task title", text: $title)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    
                    // Description Input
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
                    
                    // Priority Selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Priority")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            ForEach(TaskPriority.allCases, id: \.self) { taskPriority in
                                Button(action: { priority = taskPriority }) {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(Color(hex: taskPriority.color))
                                            .frame(width: 12, height: 12)
                                        
                                        Text(taskPriority.rawValue)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(priority == taskPriority ? Color(hex: "#3e4464") : .white)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(priority == taskPriority ? Color(hex: taskPriority.color) : Color.white.opacity(0.1))
                                    )
                                }
                            }
                        }
                    }
                    
                    // Due Date Toggle
                    HStack {
                        Text("Due Date")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Toggle("", isOn: $hasDueDate)
                            .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#fcc418")))
                    }
                    
                    if hasDueDate {
                        DatePicker("Select Date", selection: $dueDate, displayedComponents: [.date])
                            .datePickerStyle(GraphicalDatePickerStyle())
                            .accentColor(Color(hex: "#fcc418"))
                    }
                    
                    Spacer()
                    
                    // Save Button
                    Button(action: saveTask) {
                        Text("Create Task")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#3e4464"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: "#fcc418"))
                            )
                    }
                    .disabled(title.isEmpty)
                    .opacity(title.isEmpty ? 0.6 : 1.0)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
    
    private func saveTask() {
        let newTask = TaskModel(
            title: title,
            description: description,
            priority: priority,
            dueDate: hasDueDate ? dueDate : nil,
            category: category
        )
        
        viewModel.addTask(newTask)
        presentationMode.wrappedValue.dismiss()
    }
}

struct TaskDetailView: View {
    let task: TaskModel
    @ObservedObject var viewModel: TaskViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 20) {
                    // Task Title
                    Text(task.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    // Task Description
                    if !task.description.isEmpty {
                        Text(task.description)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    // Task Details
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Priority:")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: task.priority.color))
                                    .frame(width: 12, height: 12)
                                
                                Text(task.priority.rawValue)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: task.priority.color))
                            }
                        }
                        
                        HStack {
                            Text("Status:")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text(task.isCompleted ? "Completed" : "Active")
                                .font(.system(size: 16))
                                .foregroundColor(task.isCompleted ? Color(hex: "#3cc45b") : Color(hex: "#fcc418"))
                        }
                        
                        if let dueDate = task.dueDate {
                            HStack {
                                Text("Due Date:")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                Text(DateFormatter.localizedString(from: dueDate, dateStyle: .medium, timeStyle: .none))
                                    .font(.system(size: 16))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        
                        HStack {
                            Text("Created:")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text(DateFormatter.localizedString(from: task.createdDate, dateStyle: .medium, timeStyle: .short))
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    
                    Spacer()
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            viewModel.toggleTaskCompletion(task)
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text(task.isCompleted ? "Mark as Active" : "Mark as Completed")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "#3cc45b"))
                                )
                        }
                        
                        Button(action: {
                            viewModel.deleteTask(task)
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Delete Task")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.red.opacity(0.8))
                                )
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Task Details")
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
    TaskView()
}
