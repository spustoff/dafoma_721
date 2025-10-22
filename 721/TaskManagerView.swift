//
//  TaskManagerView.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import SwiftUI

// MARK: - Task Manager View
struct TaskManagerView: View {
    @ObservedObject var taskViewModel: TaskViewModel
    @ObservedObject var gameViewModel: GameViewModel
    @State private var showingAddTask = false
    @State private var showingFilters = false
    @State private var selectedTask: TaskModel?
    @State private var showingTaskDetail = false
    @State private var showingDeleteConfirmation = false
    @State private var taskToDelete: TaskModel?
    @State private var showingMultiDeleteConfirmation = false
    @State private var tasksToDelete: [TaskModel] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(hex: "#190127") ?? .black,
                        Color(hex: "#2A0845") ?? .purple.opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header with stats
                    taskStatsHeader
                    
                    // Filter and sort controls
                    filterControls
                    
                    // Task list
                    taskList
                }
            }
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTask = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView(taskViewModel: taskViewModel)
        }
        .sheet(isPresented: $showingFilters) {
            TaskFiltersView(taskViewModel: taskViewModel)
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task, taskViewModel: taskViewModel, gameViewModel: gameViewModel)
        }
        .alert("Delete Task", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { 
                taskToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let task = taskToDelete {
                    taskViewModel.deleteTask(task)
                    taskToDelete = nil
                }
            }
        } message: {
            if let task = taskToDelete {
                Text("Are you sure you want to delete '\(task.title)'? This action cannot be undone.")
            } else {
                Text("Are you sure you want to delete this task? This action cannot be undone.")
            }
        }
        .alert("Delete Multiple Tasks", isPresented: $showingMultiDeleteConfirmation) {
            Button("Cancel", role: .cancel) { 
                tasksToDelete.removeAll()
            }
            Button("Delete All", role: .destructive) {
                for task in tasksToDelete {
                    taskViewModel.deleteTask(task)
                }
                tasksToDelete.removeAll()
            }
        } message: {
            Text("Are you sure you want to delete \(tasksToDelete.count) tasks? This action cannot be undone.")
        }
    }
    
    // MARK: - Task Stats Header
    private var taskStatsHeader: some View {
        let stats = taskViewModel.getTaskStats()
        
        return VStack(spacing: 16) {
            HStack(spacing: 16) {
                StatCard(
                    title: "Total",
                    value: "\(stats.totalTasks)",
                    icon: "list.bullet",
                    color: "#A93DF7"
                )
                
                StatCard(
                    title: "Completed",
                    value: "\(stats.completedTasks)",
                    icon: "checkmark.circle.fill",
                    color: "#9EE806"
                )
                
                StatCard(
                    title: "Pending",
                    value: "\(stats.pendingTasks)",
                    icon: "clock",
                    color: "#FFD93D"
                )
                
                StatCard(
                    title: "Overdue",
                    value: "\(stats.overdueTasks)",
                    icon: "exclamationmark.triangle.fill",
                    color: "#FF6B6B"
                )
            }
            
            // Completion rate progress
            VStack(spacing: 8) {
                HStack {
                    Text("Completion Rate")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    Text("\(Int(stats.completionRate * 100))%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#9EE806") ?? .green)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#A93DF7") ?? .purple,
                                        Color(hex: "#9EE806") ?? .green
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: geometry.size.width * stats.completionRate,
                                height: 8
                            )
                            .animation(.easeInOut(duration: 0.5), value: stats.completionRate)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Filter Controls
    private var filterControls: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.6))
                
                TextField("Search tasks...", text: $taskViewModel.searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .foregroundColor(.white)
                
                if !taskViewModel.searchText.isEmpty {
                    Button {
                        taskViewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.1))
            )
            
            // Quick filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(TaskFilter.allCases, id: \.rawValue) { filter in
                        FilterChip(
                            title: filter.rawValue,
                            icon: filter.icon,
                            isSelected: taskViewModel.currentFilter == filter
                        ) {
                            taskViewModel.applyFilter(filter)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
    
    // MARK: - Task List
    private var taskList: some View {
        Group {
            if taskViewModel.filteredTasks.isEmpty {
                emptyStateView
            } else {
                List {
                    ForEach(taskViewModel.filteredTasks) { task in
                        TaskRowView(
                            task: task,
                            onTap: { selectedTask = task },
                            onComplete: { taskViewModel.completeTask(task) },
                            onStart: { 
                                taskViewModel.startTask(task)
                                gameViewModel.startTask(task)
                            }
                        )
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: handleDeleteTasks)
                }
                .listStyle(PlainListStyle())
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.badge.questionmark")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.4))
            
            VStack(spacing: 8) {
                Text("No Tasks Found")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(taskViewModel.searchText.isEmpty ? 
                     "Create your first task to begin your quantum journey" :
                     "No tasks match your search criteria")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            Button("Create Task") {
                showingAddTask = true
            }
            .buttonStyle(PrimaryQuantumButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(40)
    }
    
    // MARK: - Delete Handling
    private func handleDeleteTasks(at offsets: IndexSet) {
        let tasks = offsets.map { taskViewModel.filteredTasks[$0] }
        
        if tasks.count == 1 {
            taskToDelete = tasks.first
            showingDeleteConfirmation = true
        } else {
            tasksToDelete = tasks
            showingMultiDeleteConfirmation = true
        }
    }
}

// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: color) ?? .white)
                .frame(height: 20) // Fixed icon height
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, minHeight: 80) // Fixed minimum height
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .frame(width: 16) // Fixed icon width
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: 70, minHeight: 32) // Fixed minimum size
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? 
                          Color(hex: "#A93DF7") ?? .purple :
                          Color.white.opacity(0.1))
            )
            .foregroundColor(isSelected ? .white : .white.opacity(0.7))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TaskRowView: View {
    let task: TaskModel
    let onTap: () -> Void
    let onComplete: () -> Void
    let onStart: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Priority indicator
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(hex: task.priority.color) ?? .gray)
                    .frame(width: 4, height: 50)
                
                // Task content
                VStack(alignment: .leading, spacing: 8) {
                    // Title and category row
                    HStack(alignment: .top, spacing: 8) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(task.title)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            // Description always takes same space
                            Text(task.description.isEmpty ? " " : task.description)
                                .font(.system(size: 14))
                                .foregroundColor(task.description.isEmpty ? .clear : .white.opacity(0.7))
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Category badge - fixed size
                        HStack(spacing: 4) {
                            Image(systemName: task.category.icon)
                                .font(.system(size: 10))
                            
                            Text(task.category.rawValue)
                                .font(.system(size: 10, weight: .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.1))
                        )
                        .foregroundColor(.white.opacity(0.7))
                        .frame(minWidth: 60)
                    }
                    
                    // Bottom info row - fixed height
                    HStack(spacing: 12) {
                        // Due date
                        if let dueDate = task.dueDate {
                            HStack(spacing: 4) {
                                Image(systemName: task.isOverdue ? "exclamationmark.triangle.fill" : "calendar")
                                    .font(.system(size: 11))
                                    .foregroundColor(task.isOverdue ? .red : .white.opacity(0.6))
                                
                                Text(formatDueDate(dueDate))
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(task.isOverdue ? .red : .white.opacity(0.6))
                                    .lineLimit(1)
                            }
                        } else {
                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 11))
                                    .foregroundColor(.clear)
                                Text("No due date")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(.clear)
                            }
                        }
                        
                        Spacer()
                        
                        // Duration and points - fixed layout
                        HStack(spacing: 8) {
                            HStack(spacing: 2) {
                                Image(systemName: "clock")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.6))
                                
                                Text(formatDuration(task.estimatedDuration))
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(.white.opacity(0.6))
                                    .lineLimit(1)
                            }
                            
                            HStack(spacing: 2) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                                
                                Text("\(task.quantumPoints)")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .frame(height: 20) // Fixed height for consistency
                }
                
                // Action buttons
                VStack(spacing: 8) {
                    if task.status == .completed {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    } else {
                        Button(action: onComplete) {
                            Image(systemName: "circle")
                                .font(.system(size: 24))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        if task.status == .pending {
                            Button(action: onStart) {
                                Image(systemName: "play.circle")
                                    .font(.system(size: 20))
                                    .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .frame(minHeight: 120) // Fixed minimum height
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                task.status == .inProgress ? 
                                Color(hex: "#A93DF7") ?? .purple :
                                Color.clear,
                                lineWidth: 2
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatDueDate(_ date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE"
            return formatter.string(from: date)
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            return formatter.string(from: date)
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Add Task View
struct AddTaskView: View {
    @ObservedObject var taskViewModel: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Task title", text: $taskViewModel.newTaskTitle)
                    
                    TextField("Description (optional)", text: $taskViewModel.newTaskDescription)
                        .lineLimit(3)
                } header: {
                    Text("Task Details")
                }
                
                Section {
                    Picker("Priority", selection: $taskViewModel.newTaskPriority) {
                        ForEach(TaskPriority.allCases, id: \.rawValue) { priority in
                            HStack {
                                Circle()
                                    .fill(Color(hex: priority.color) ?? .gray)
                                    .frame(width: 12, height: 12)
                                
                                Text(priority.rawValue)
                            }
                            .tag(priority)
                        }
                    }
                    
                    Picker("Category", selection: $taskViewModel.newTaskCategory) {
                        ForEach(TaskCategory.allCases, id: \.rawValue) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                } header: {
                    Text("Classification")
                }
                
                Section {
                    Toggle("Set due date", isOn: $taskViewModel.newTaskHasDueDate)
                    
                    if taskViewModel.newTaskHasDueDate {
                        DatePicker("Due date", selection: Binding(
                            get: { taskViewModel.newTaskDueDate ?? Date() },
                            set: { taskViewModel.newTaskDueDate = $0 }
                        ), displayedComponents: [.date, .hourAndMinute])
                    }
                    
                    HStack {
                        Text("Estimated duration")
                        
                        Spacer()
                        
                        Picker("Duration", selection: $taskViewModel.newTaskEstimatedDuration) {
                            Text("15 min").tag(TimeInterval(900))
                            Text("30 min").tag(TimeInterval(1800))
                            Text("1 hour").tag(TimeInterval(3600))
                            Text("2 hours").tag(TimeInterval(7200))
                            Text("4 hours").tag(TimeInterval(14400))
                            Text("8 hours").tag(TimeInterval(28800))
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                } header: {
                    Text("Scheduling")
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        taskViewModel.addTask()
                        dismiss()
                    }
                    .disabled(taskViewModel.newTaskTitle.isEmpty)
                }
            }
        }
    }
}

// MARK: - Task Filters View
struct TaskFiltersView: View {
    @ObservedObject var taskViewModel: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    Picker("Filter", selection: $taskViewModel.currentFilter) {
                        ForEach(TaskFilter.allCases, id: \.rawValue) { filter in
                            HStack {
                                Image(systemName: filter.icon)
                                Text(filter.rawValue)
                            }
                            .tag(filter)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                } header: {
                    Text("Filter Tasks")
                }
                
                Section {
                    Picker("Sort by", selection: $taskViewModel.currentSort) {
                        ForEach(TaskSortOption.allCases, id: \.rawValue) { sort in
                            HStack {
                                Image(systemName: sort.icon)
                                Text(sort.rawValue)
                            }
                            .tag(sort)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Toggle("Ascending order", isOn: $taskViewModel.isAscending)
                } header: {
                    Text("Sort Options")
                }
                
                Section {
                    if let selectedCategory = taskViewModel.selectedCategory {
                        HStack {
                            Text("Category: \(selectedCategory.rawValue)")
                            
                            Spacer()
                            
                            Button("Clear") {
                                taskViewModel.selectedCategory = nil
                            }
                        }
                    } else {
                        Picker("Filter by category", selection: $taskViewModel.selectedCategory) {
                            Text("All Categories").tag(TaskCategory?.none)
                            
                            ForEach(TaskCategory.allCases, id: \.rawValue) { category in
                                HStack {
                                    Image(systemName: category.icon)
                                    Text(category.rawValue)
                                }
                                .tag(TaskCategory?.some(category))
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    
                    if let selectedPriority = taskViewModel.selectedPriority {
                        HStack {
                            Text("Priority: \(selectedPriority.rawValue)")
                            
                            Spacer()
                            
                            Button("Clear") {
                                taskViewModel.selectedPriority = nil
                            }
                        }
                    } else {
                        Picker("Filter by priority", selection: $taskViewModel.selectedPriority) {
                            Text("All Priorities").tag(TaskPriority?.none)
                            
                            ForEach(TaskPriority.allCases, id: \.rawValue) { priority in
                                HStack {
                                    Circle()
                                        .fill(Color(hex: priority.color) ?? .gray)
                                        .frame(width: 12, height: 12)
                                    Text(priority.rawValue)
                                }
                                .tag(TaskPriority?.some(priority))
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                } header: {
                    Text("Advanced Filters")
                }
                
                Section {
                    Toggle("Show completed tasks", isOn: $taskViewModel.showCompletedTasks)
                } header: {
                    Text("Display Options")
                }
            }
            .navigationTitle("Filters & Sort")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Task Detail View
struct TaskDetailView: View {
    let task: TaskModel
    @ObservedObject var taskViewModel: TaskViewModel
    @ObservedObject var gameViewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditTask = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Task header
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(task.title)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                                
                                if !task.description.isEmpty {
                                    Text(task.description)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("\(task.quantumPoints) QP")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                                
                                Text(task.status.rawValue)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                        
                        // Priority and category
                        HStack {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: task.priority.color) ?? .gray)
                                    .frame(width: 12, height: 12)
                                
                                Text(task.priority.rawValue)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            
                            Spacer()
                            
                            HStack(spacing: 8) {
                                Image(systemName: task.category.icon)
                                    .font(.system(size: 14))
                                
                                Text(task.category.rawValue)
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color(hex: task.priority.color) ?? .white, lineWidth: 2)
                            )
                    )
                    
                    // Task details
                    VStack(spacing: 16) {
                        if let dueDate = task.dueDate {
                            DetailRow(
                                title: "Due Date",
                                value: formatDetailDate(dueDate),
                                icon: "calendar",
                                color: task.isOverdue ? "#FF6B6B" : "#A93DF7"
                            )
                        }
                        
                        DetailRow(
                            title: "Estimated Duration",
                            value: formatDuration(task.estimatedDuration),
                            icon: "clock",
                            color: "#9EE806"
                        )
                        
                        if let actualDuration = task.actualDuration {
                            DetailRow(
                                title: "Actual Duration",
                                value: formatDuration(actualDuration),
                                icon: "timer",
                                color: "#FFD93D"
                            )
                        }
                        
                        DetailRow(
                            title: "Created",
                            value: formatDetailDate(task.createdAt),
                            icon: "plus.circle",
                            color: "#A93DF7"
                        )
                        
                        if let completedAt = task.completedAt {
                            DetailRow(
                                title: "Completed",
                                value: formatDetailDate(completedAt),
                                icon: "checkmark.circle",
                                color: "#9EE806"
                            )
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.1))
                    )
                    
                    // Action buttons
                    VStack(spacing: 12) {
                        if task.status != .completed {
                            if task.status == .pending {
                                Button("Start Task") {
                                    taskViewModel.startTask(task)
                                    gameViewModel.startTask(task)
                                    dismiss()
                                }
                                .buttonStyle(PrimaryQuantumButtonStyle())
                                .frame(maxWidth: .infinity)
                            }
                            
                            Button("Mark Complete") {
                                taskViewModel.completeTask(task)
                                dismiss()
                            }
                            .buttonStyle(PrimaryQuantumButtonStyle())
                            .frame(maxWidth: .infinity)
                        }
                        
                        Button("Edit Task") {
                            taskViewModel.prepareEditTask(task)
                            showingEditTask = true
                        }
                        .buttonStyle(SecondaryQuantumButtonStyle())
                        .frame(maxWidth: .infinity)
                        
                        Button("Duplicate Task") {
                            taskViewModel.duplicateTask(task)
                            dismiss()
                        }
                        .buttonStyle(SecondaryQuantumButtonStyle())
                        .frame(maxWidth: .infinity)
                        
                        Button("Delete Task") {
                            showingDeleteConfirmation = true
                        }
                        .buttonStyle(DangerQuantumButtonStyle())
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(20)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "#190127") ?? .black,
                        Color(hex: "#2A0845") ?? .purple.opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .sheet(isPresented: $showingEditTask) {
            EditTaskView(taskViewModel: taskViewModel)
        }
        .alert("Delete Task", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                taskViewModel.deleteTask(task)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete '\(task.title)'? This action cannot be undone.")
        }
    }
    
    private func formatDetailDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours) hour\(hours == 1 ? "" : "s") \(minutes) minute\(minutes == 1 ? "" : "s")"
        } else {
            return "\(minutes) minute\(minutes == 1 ? "" : "s")"
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    let icon: String
    let color: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: color) ?? .white)
                .frame(width: 24)
            
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Edit Task View
struct EditTaskView: View {
    @ObservedObject var taskViewModel: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Task title", text: $taskViewModel.newTaskTitle)
                    
                    TextField("Description (optional)", text: $taskViewModel.newTaskDescription)
                        .lineLimit(3)
                } header: {
                    Text("Task Details")
                }
                
                Section {
                    Picker("Priority", selection: $taskViewModel.newTaskPriority) {
                        ForEach(TaskPriority.allCases, id: \.rawValue) { priority in
                            HStack {
                                Circle()
                                    .fill(Color(hex: priority.color) ?? .gray)
                                    .frame(width: 12, height: 12)
                                
                                Text(priority.rawValue)
                            }
                            .tag(priority)
                        }
                    }
                    
                    Picker("Category", selection: $taskViewModel.newTaskCategory) {
                        ForEach(TaskCategory.allCases, id: \.rawValue) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                } header: {
                    Text("Classification")
                }
                
                Section {
                    Toggle("Set due date", isOn: $taskViewModel.newTaskHasDueDate)
                    
                    if taskViewModel.newTaskHasDueDate {
                        DatePicker("Due date", selection: Binding(
                            get: { taskViewModel.newTaskDueDate ?? Date() },
                            set: { taskViewModel.newTaskDueDate = $0 }
                        ), displayedComponents: [.date, .hourAndMinute])
                    }
                    
                    HStack {
                        Text("Estimated duration")
                        
                        Spacer()
                        
                        Picker("Duration", selection: $taskViewModel.newTaskEstimatedDuration) {
                            Text("15 min").tag(TimeInterval(900))
                            Text("30 min").tag(TimeInterval(1800))
                            Text("1 hour").tag(TimeInterval(3600))
                            Text("2 hours").tag(TimeInterval(7200))
                            Text("4 hours").tag(TimeInterval(14400))
                            Text("8 hours").tag(TimeInterval(28800))
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                } header: {
                    Text("Scheduling")
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        taskViewModel.saveEditedTask()
                        dismiss()
                    }
                    .disabled(taskViewModel.newTaskTitle.isEmpty)
                }
            }
        }
    }
}

#Preview {
    TaskManagerView(
        taskViewModel: TaskViewModel(),
        gameViewModel: GameViewModel(
            userSession: UserSession(),
            analytics: AnalyticsService()
        )
    )
}
