//
//  TaskViewModel.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Task Filter
enum TaskFilter: String, CaseIterable {
    case all = "All"
    case pending = "Pending"
    case inProgress = "In Progress"
    case completed = "Completed"
    case overdue = "Overdue"
    case today = "Today"
    case thisWeek = "This Week"
    
    var icon: String {
        switch self {
        case .all: return "list.bullet"
        case .pending: return "clock"
        case .inProgress: return "play.circle"
        case .completed: return "checkmark.circle"
        case .overdue: return "exclamationmark.triangle"
        case .today: return "calendar"
        case .thisWeek: return "calendar.badge.clock"
        }
    }
}

// MARK: - Task Sort Option
enum TaskSortOption: String, CaseIterable {
    case dueDate = "Due Date"
    case priority = "Priority"
    case createdDate = "Created Date"
    case category = "Category"
    case estimatedDuration = "Duration"
    
    var icon: String {
        switch self {
        case .dueDate: return "calendar.badge.clock"
        case .priority: return "exclamationmark.circle"
        case .createdDate: return "clock.arrow.circlepath"
        case .category: return "folder"
        case .estimatedDuration: return "timer"
        }
    }
}

// MARK: - Task View Model
class TaskViewModel: ObservableObject {
    @Published var tasks: [TaskModel] = []
    @Published var filteredTasks: [TaskModel] = []
    @Published var currentFilter: TaskFilter = .all
    @Published var currentSort: TaskSortOption = .dueDate
    @Published var isAscending: Bool = true
    @Published var searchText: String = ""
    @Published var selectedCategory: TaskCategory?
    @Published var selectedPriority: TaskPriority?
    @Published var showCompletedTasks: Bool = true
    @Published var isLoading: Bool = false
    @Published var showingTaskDetail: Bool = false
    @Published var selectedTask: TaskModel?
    
    // Task creation
    @Published var showingAddTask: Bool = false
    @Published var newTaskTitle: String = ""
    @Published var newTaskDescription: String = ""
    @Published var newTaskPriority: TaskPriority = .medium
    @Published var newTaskCategory: TaskCategory = .personal
    @Published var newTaskDueDate: Date?
    @Published var newTaskEstimatedDuration: TimeInterval = 3600
    @Published var newTaskHasDueDate: Bool = false
    
    // Analytics integration
    private var analytics: AnalyticsService?
    private var userSession: UserSession?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTasks()
        setupSearchBinding()
        generateSampleTasks()
    }
    
    func configure(analytics: AnalyticsService, userSession: UserSession) {
        self.analytics = analytics
        self.userSession = userSession
    }
    
    // MARK: - Setup
    private func setupSearchBinding() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.applyFiltersAndSort()
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest4($currentFilter, $currentSort, $isAscending, $showCompletedTasks)
            .sink { [weak self] _, _, _, _ in
                self?.applyFiltersAndSort()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Task Management
    func addTask() {
        let newTask = TaskModel(
            title: newTaskTitle,
            description: newTaskDescription,
            priority: newTaskPriority,
            category: newTaskCategory,
            dueDate: newTaskHasDueDate ? newTaskDueDate : nil,
            estimatedDuration: newTaskEstimatedDuration
        )
        
        tasks.append(newTask)
        saveTasks()
        applyFiltersAndSort()
        clearNewTaskForm()
        
        analytics?.trackEvent(AnalyticsEvent(
            name: "task_created",
            parameters: [
                "category": newTask.category.rawValue,
                "priority": newTask.priority.rawValue,
                "has_due_date": newTask.dueDate != nil
            ]
        ))
    }
    
    func updateTask(_ task: TaskModel) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()
            applyFiltersAndSort()
        }
    }
    
    func deleteTask(_ task: TaskModel) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
        applyFiltersAndSort()
        
        analytics?.trackEvent(AnalyticsEvent(
            name: "task_deleted",
            parameters: [
                "category": task.category.rawValue,
                "priority": task.priority.rawValue,
                "status": task.status.rawValue
            ]
        ))
    }
    
    func deleteTasks(at offsets: IndexSet) {
        let tasksToDelete = offsets.map { filteredTasks[$0] }
        
        for task in tasksToDelete {
            deleteTask(task)
        }
    }
    
    func completeTask(_ task: TaskModel) {
        var updatedTask = task
        updatedTask.markCompleted()
        updateTask(updatedTask)
        
        userSession?.completeTask(updatedTask)
        analytics?.trackTaskCompletion(updatedTask)
    }
    
    func startTask(_ task: TaskModel) {
        var updatedTask = task
        updatedTask.startTask()
        updateTask(updatedTask)
        
        analytics?.trackTaskStarted(updatedTask)
    }
    
    func duplicateTask(_ task: TaskModel) {
        var duplicatedTask = task
        duplicatedTask = TaskModel(
            title: "\(task.title) (Copy)",
            description: task.description,
            priority: task.priority,
            category: task.category,
            dueDate: task.dueDate,
            estimatedDuration: task.estimatedDuration,
            isGameTask: task.isGameTask
        )
        
        tasks.append(duplicatedTask)
        saveTasks()
        applyFiltersAndSort()
    }
    
    // MARK: - Filtering and Sorting
    func applyFilter(_ filter: TaskFilter) {
        currentFilter = filter
        applyFiltersAndSort()
    }
    
    func applySort(_ sort: TaskSortOption, ascending: Bool = true) {
        currentSort = sort
        isAscending = ascending
        applyFiltersAndSort()
    }
    
    private func applyFiltersAndSort() {
        var filtered = tasks
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Apply status filter
        switch currentFilter {
        case .all:
            break
        case .pending:
            filtered = filtered.filter { $0.status == .pending }
        case .inProgress:
            filtered = filtered.filter { $0.status == .inProgress }
        case .completed:
            filtered = filtered.filter { $0.status == .completed }
        case .overdue:
            filtered = filtered.filter { $0.isOverdue }
        case .today:
            let today = Calendar.current.startOfDay(for: Date())
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today) ?? Date()
            filtered = filtered.filter { task in
                guard let dueDate = task.dueDate else { return false }
                return dueDate >= today && dueDate < tomorrow
            }
        case .thisWeek:
            let calendar = Calendar.current
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            let weekEnd = calendar.date(byAdding: .weekOfYear, value: 1, to: weekStart) ?? Date()
            filtered = filtered.filter { task in
                guard let dueDate = task.dueDate else { return false }
                return dueDate >= weekStart && dueDate < weekEnd
            }
        }
        
        // Apply category filter
        if let selectedCategory = selectedCategory {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        // Apply priority filter
        if let selectedPriority = selectedPriority {
            filtered = filtered.filter { $0.priority == selectedPriority }
        }
        
        // Apply completed tasks visibility
        if !showCompletedTasks {
            filtered = filtered.filter { $0.status != .completed }
        }
        
        // Apply sorting
        filtered.sort { task1, task2 in
            let result: Bool
            
            switch currentSort {
            case .dueDate:
                let date1 = task1.dueDate ?? Date.distantFuture
                let date2 = task2.dueDate ?? Date.distantFuture
                result = date1 < date2
            case .priority:
                result = task1.priority.points > task2.priority.points
            case .createdDate:
                result = task1.createdAt < task2.createdAt
            case .category:
                result = task1.category.rawValue < task2.category.rawValue
            case .estimatedDuration:
                result = task1.estimatedDuration < task2.estimatedDuration
            }
            
            return isAscending ? result : !result
        }
        
        filteredTasks = filtered
    }
    
    // MARK: - Task Statistics
    func getTaskStats() -> TaskStats {
        let totalTasks = tasks.count
        let completedTasks = tasks.filter { $0.status == .completed }.count
        let pendingTasks = tasks.filter { $0.status == .pending }.count
        let inProgressTasks = tasks.filter { $0.status == .inProgress }.count
        let overdueTasks = tasks.filter { $0.isOverdue }.count
        
        let completionRate = totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) : 0.0
        
        let totalEstimatedTime = tasks.reduce(0) { $0 + $1.estimatedDuration }
        let totalActualTime = tasks.compactMap { $0.actualDuration }.reduce(0, +)
        
        let averageCompletionTime = completedTasks > 0 ? totalActualTime / Double(completedTasks) : 0.0
        
        return TaskStats(
            totalTasks: totalTasks,
            completedTasks: completedTasks,
            pendingTasks: pendingTasks,
            inProgressTasks: inProgressTasks,
            overdueTasks: overdueTasks,
            completionRate: completionRate,
            totalEstimatedTime: totalEstimatedTime,
            totalActualTime: totalActualTime,
            averageCompletionTime: averageCompletionTime
        )
    }
    
    func getTasksByCategory() -> [TaskCategory: Int] {
        var categoryCount: [TaskCategory: Int] = [:]
        
        for category in TaskCategory.allCases {
            categoryCount[category] = tasks.filter { $0.category == category }.count
        }
        
        return categoryCount
    }
    
    func getTasksByPriority() -> [TaskPriority: Int] {
        var priorityCount: [TaskPriority: Int] = [:]
        
        for priority in TaskPriority.allCases {
            priorityCount[priority] = tasks.filter { $0.priority == priority }.count
        }
        
        return priorityCount
    }
    
    func getUpcomingTasks(limit: Int = 5) -> [TaskModel] {
        let upcoming = tasks
            .filter { $0.status != .completed && $0.dueDate != nil }
            .sorted { task1, task2 in
                guard let date1 = task1.dueDate, let date2 = task2.dueDate else { return false }
                return date1 < date2
            }
        
        return Array(upcoming.prefix(limit))
    }
    
    func getOverdueTasks() -> [TaskModel] {
        return tasks.filter { $0.isOverdue }
    }
    
    func getTodaysTasks() -> [TaskModel] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today) ?? Date()
        
        return tasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate >= today && dueDate < tomorrow
        }
    }
    
    // MARK: - Task Form Management
    func clearNewTaskForm() {
        newTaskTitle = ""
        newTaskDescription = ""
        newTaskPriority = .medium
        newTaskCategory = .personal
        newTaskDueDate = nil
        newTaskEstimatedDuration = 3600
        newTaskHasDueDate = false
    }
    
    func prepareEditTask(_ task: TaskModel) {
        selectedTask = task
        newTaskTitle = task.title
        newTaskDescription = task.description
        newTaskPriority = task.priority
        newTaskCategory = task.category
        newTaskDueDate = task.dueDate
        newTaskEstimatedDuration = task.estimatedDuration
        newTaskHasDueDate = task.dueDate != nil
        showingTaskDetail = true
    }
    
    func saveEditedTask() {
        guard var task = selectedTask else { return }
        
        task.title = newTaskTitle
        task.description = newTaskDescription
        task.priority = newTaskPriority
        task.category = newTaskCategory
        task.dueDate = newTaskHasDueDate ? newTaskDueDate : nil
        task.estimatedDuration = newTaskEstimatedDuration
        
        updateTask(task)
        clearNewTaskForm()
        showingTaskDetail = false
        selectedTask = nil
    }
    
    // MARK: - Bulk Operations
    func markAllAsCompleted(in category: TaskCategory) {
        let tasksToComplete = tasks.filter { $0.category == category && $0.status != .completed }
        
        for task in tasksToComplete {
            completeTask(task)
        }
    }
    
    func deleteAllCompleted() {
        let completedTasks = tasks.filter { $0.status == .completed }
        
        for task in completedTasks {
            deleteTask(task)
        }
    }
    
    func archiveCompletedTasks() {
        for i in tasks.indices {
            if tasks[i].status == .completed {
                tasks[i].status = .archived
            }
        }
        
        saveTasks()
        applyFiltersAndSort()
    }
    
    // MARK: - Smart Suggestions
    func getSmartSuggestions() -> [String] {
        var suggestions: [String] = []
        
        // Suggest based on overdue tasks
        let overdueTasks = getOverdueTasks()
        if !overdueTasks.isEmpty {
            suggestions.append("You have \(overdueTasks.count) overdue task(s). Consider prioritizing them.")
        }
        
        // Suggest based on today's tasks
        let todaysTasks = getTodaysTasks()
        if !todaysTasks.isEmpty {
            suggestions.append("You have \(todaysTasks.count) task(s) due today.")
        }
        
        // Suggest based on workload
        let pendingTasks = tasks.filter { $0.status == .pending }
        if pendingTasks.count > 10 {
            suggestions.append("You have many pending tasks. Consider breaking them into smaller chunks.")
        }
        
        // Suggest based on categories
        let categoryStats = getTasksByCategory()
        if let dominantCategory = categoryStats.max(by: { $0.value < $1.value }) {
            if dominantCategory.value > tasks.count / 2 {
                suggestions.append("Most of your tasks are in \(dominantCategory.key.rawValue). Consider diversifying.")
            }
        }
        
        return suggestions
    }
    
    // MARK: - Persistence
    private func saveTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: "user_tasks")
        }
    }
    
    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "user_tasks"),
           let decodedTasks = try? JSONDecoder().decode([TaskModel].self, from: data) {
            tasks = decodedTasks
            applyFiltersAndSort()
        }
    }
    
    // MARK: - Sample Data Generation
    private func generateSampleTasks() {
        if tasks.isEmpty {
            tasks = TaskModel.sampleTasks
            
            // Add some additional sample tasks for better demonstration
            let additionalTasks = [
                TaskModel(
                    title: "Review Quantum Documentation",
                    description: "Go through the latest quantum mechanics research papers",
                    priority: .medium,
                    category: .learning,
                    dueDate: Calendar.current.date(byAdding: .day, value: 3, to: Date()),
                    estimatedDuration: 5400 // 1.5 hours
                ),
                TaskModel(
                    title: "Team Standup Meeting",
                    description: "Daily sync with the development team",
                    priority: .high,
                    category: .work,
                    dueDate: Calendar.current.date(byAdding: .hour, value: 2, to: Date()),
                    estimatedDuration: 1800 // 30 minutes
                ),
                TaskModel(
                    title: "Grocery Shopping",
                    description: "Buy ingredients for the week's meals",
                    priority: .low,
                    category: .personal,
                    dueDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
                    estimatedDuration: 3600 // 1 hour
                )
            ]
            
            tasks.append(contentsOf: additionalTasks)
            saveTasks()
            applyFiltersAndSort()
        }
    }
    
    // MARK: - Utility Methods
    func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    func formatDueDate(_ date: Date) -> String {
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
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

// MARK: - Task Stats
struct TaskStats {
    let totalTasks: Int
    let completedTasks: Int
    let pendingTasks: Int
    let inProgressTasks: Int
    let overdueTasks: Int
    let completionRate: Double
    let totalEstimatedTime: TimeInterval
    let totalActualTime: TimeInterval
    let averageCompletionTime: TimeInterval
}
