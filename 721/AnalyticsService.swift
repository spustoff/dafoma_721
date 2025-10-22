//
//  AnalyticsService.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Analytics Event
struct AnalyticsEvent {
    let name: String
    let parameters: [String: Any]
    let timestamp: Date
    
    init(name: String, parameters: [String: Any] = [:]) {
        self.name = name
        self.parameters = parameters
        self.timestamp = Date()
    }
}

// MARK: - Productivity Metrics
struct ProductivityMetrics {
    let tasksCompletedToday: Int
    let averageCompletionTime: TimeInterval
    let productivityScore: Double
    let streakDays: Int
    let weeklyProgress: Double
    let monthlyProgress: Double
    let focusTimeToday: TimeInterval
    let categoriesWorkedOn: Set<TaskCategory>
    let priorityDistribution: [TaskPriority: Int]
    
    var productivityLevel: ProductivityLevel {
        switch productivityScore {
        case 0..<0.3: return .low
        case 0.3..<0.6: return .medium
        case 0.6..<0.8: return .high
        case 0.8...1.0: return .excellent
        default: return .low
        }
    }
}

enum ProductivityLevel: String, CaseIterable {
    case low = "Quantum Fluctuation"
    case medium = "Temporal Stability"
    case high = "Quantum Resonance"
    case excellent = "Temporal Mastery"
    
    var color: String {
        switch self {
        case .low: return "#FF6B6B"
        case .medium: return "#FFD93D"
        case .high: return "#A93DF7"
        case .excellent: return "#9EE806"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "waveform.path.ecg"
        case .medium: return "waveform"
        case .high: return "waveform.path.badge.plus"
        case .excellent: return "sparkles"
        }
    }
}

// MARK: - Time Period
enum TimePeriod: String, CaseIterable {
    case today = "Today"
    case week = "This Week"
    case month = "This Month"
    case year = "This Year"
    case all = "All Time"
    
    var dateRange: (start: Date, end: Date) {
        let calendar = Calendar.current
        let now = Date()
        
        switch self {
        case .today:
            let start = calendar.startOfDay(for: now)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? now
            return (start, end)
        case .week:
            let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            let end = calendar.date(byAdding: .weekOfYear, value: 1, to: start) ?? now
            return (start, end)
        case .month:
            let start = calendar.dateInterval(of: .month, for: now)?.start ?? now
            let end = calendar.date(byAdding: .month, value: 1, to: start) ?? now
            return (start, end)
        case .year:
            let start = calendar.dateInterval(of: .year, for: now)?.start ?? now
            let end = calendar.date(byAdding: .year, value: 1, to: start) ?? now
            return (start, end)
        case .all:
            return (Date.distantPast, Date.distantFuture)
        }
    }
}

// MARK: - Chart Data Point
struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
    let label: String
    
    init(date: Date, value: Double, label: String = "") {
        self.date = date
        self.value = value
        self.label = label.isEmpty ? DateFormatter.chartLabel.string(from: date) : label
    }
}

// MARK: - Analytics Service
class AnalyticsService: ObservableObject {
    @Published var currentMetrics: ProductivityMetrics
    @Published var weeklyData: [ChartDataPoint] = []
    @Published var monthlyData: [ChartDataPoint] = []
    @Published var categoryData: [ChartDataPoint] = []
    @Published var priorityData: [ChartDataPoint] = []
    
    private var events: [AnalyticsEvent] = []
    private var tasks: [TaskModel] = []
    
    init() {
        self.currentMetrics = ProductivityMetrics(
            tasksCompletedToday: 0,
            averageCompletionTime: 0,
            productivityScore: 0.0,
            streakDays: 0,
            weeklyProgress: 0.0,
            monthlyProgress: 0.0,
            focusTimeToday: 0,
            categoriesWorkedOn: [],
            priorityDistribution: [:]
        )
        
        loadStoredData()
        generateInitialData()
    }
    
    // MARK: - Event Tracking
    func trackEvent(_ event: AnalyticsEvent) {
        events.append(event)
        saveEvents()
        
        // Update metrics based on event
        updateMetricsForEvent(event)
    }
    
    func trackTaskCompletion(_ task: TaskModel) {
        let event = AnalyticsEvent(
            name: "task_completed",
            parameters: [
                "task_id": task.id.uuidString,
                "category": task.category.rawValue,
                "priority": task.priority.rawValue,
                "duration": task.actualDuration ?? 0,
                "points": task.completionBonus
            ]
        )
        
        trackEvent(event)
        tasks.append(task)
        saveTasks()
        updateAllMetrics()
    }
    
    func trackTaskStarted(_ task: TaskModel) {
        let event = AnalyticsEvent(
            name: "task_started",
            parameters: [
                "task_id": task.id.uuidString,
                "category": task.category.rawValue,
                "priority": task.priority.rawValue
            ]
        )
        
        trackEvent(event)
    }
    
    func trackFeatureUsed(_ feature: String) {
        let event = AnalyticsEvent(
            name: "feature_used",
            parameters: ["feature": feature]
        )
        
        trackEvent(event)
    }
    
    // MARK: - Metrics Calculation
    private func updateAllMetrics() {
        let today = Calendar.current.startOfDay(for: Date())
        let todayTasks = tasks.filter { Calendar.current.isDate($0.completedAt ?? Date.distantPast, inSameDayAs: today) }
        
        let tasksCompletedToday = todayTasks.count
        let averageCompletionTime = calculateAverageCompletionTime(for: todayTasks)
        let productivityScore = calculateProductivityScore()
        let streakDays = calculateStreakDays()
        let weeklyProgress = calculateWeeklyProgress()
        let monthlyProgress = calculateMonthlyProgress()
        let focusTimeToday = calculateFocusTime(for: todayTasks)
        let categoriesWorkedOn = Set(todayTasks.map { $0.category })
        let priorityDistribution = calculatePriorityDistribution(for: todayTasks)
        
        currentMetrics = ProductivityMetrics(
            tasksCompletedToday: tasksCompletedToday,
            averageCompletionTime: averageCompletionTime,
            productivityScore: productivityScore,
            streakDays: streakDays,
            weeklyProgress: weeklyProgress,
            monthlyProgress: monthlyProgress,
            focusTimeToday: focusTimeToday,
            categoriesWorkedOn: categoriesWorkedOn,
            priorityDistribution: priorityDistribution
        )
        
        updateChartData()
    }
    
    private func calculateAverageCompletionTime(for tasks: [TaskModel]) -> TimeInterval {
        let completedTasks = tasks.filter { $0.actualDuration != nil }
        guard !completedTasks.isEmpty else { return 0 }
        
        let totalTime = completedTasks.compactMap { $0.actualDuration }.reduce(0, +)
        return totalTime / Double(completedTasks.count)
    }
    
    private func calculateProductivityScore() -> Double {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        let weekTasks = tasks.filter { task in
            guard let completedAt = task.completedAt else { return false }
            return completedAt >= weekStart
        }
        
        guard !weekTasks.isEmpty else { return 0.0 }
        
        // Calculate score based on various factors
        var score = 0.0
        
        // Task completion rate (40% of score)
        let completionRate = Double(weekTasks.count) / 7.0 // Assuming 1 task per day is baseline
        score += min(completionRate, 1.0) * 0.4
        
        // Efficiency (30% of score) - completing tasks faster than estimated
        let efficientTasks = weekTasks.filter { task in
            guard let actual = task.actualDuration else { return false }
            return actual <= task.estimatedDuration
        }
        let efficiencyRate = Double(efficientTasks.count) / Double(weekTasks.count)
        score += efficiencyRate * 0.3
        
        // Consistency (20% of score) - working on different days
        let uniqueDays: Set<Date> = Set(weekTasks.compactMap { task in
            guard let completedAt = task.completedAt else { return nil }
            return calendar.startOfDay(for: completedAt)
        })
        let consistencyRate = Double(uniqueDays.count) / 7.0
        score += min(consistencyRate, 1.0) * 0.2
        
        // Priority handling (10% of score) - completing high priority tasks
        let highPriorityTasks = weekTasks.filter { $0.priority == .high || $0.priority == .critical }
        let priorityRate = weekTasks.isEmpty ? 0.0 : Double(highPriorityTasks.count) / Double(weekTasks.count)
        score += priorityRate * 0.1
        
        return min(score, 1.0)
    }
    
    private func calculateStreakDays() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())
        
        while true {
            let dayTasks = tasks.filter { task in
                guard let completedAt = task.completedAt else { return false }
                return calendar.isDate(completedAt, inSameDayAs: currentDate)
            }
            
            if dayTasks.isEmpty {
                break
            }
            
            streak += 1
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        }
        
        return streak
    }
    
    private func calculateWeeklyProgress() -> Double {
        let weeklyGoal = 10 // Default weekly goal
        let weekTasks = getTasksForPeriod(.week)
        return min(Double(weekTasks.count) / Double(weeklyGoal), 1.0)
    }
    
    private func calculateMonthlyProgress() -> Double {
        let monthlyGoal = 50 // Default monthly goal
        let monthTasks = getTasksForPeriod(.month)
        return min(Double(monthTasks.count) / Double(monthlyGoal), 1.0)
    }
    
    private func calculateFocusTime(for tasks: [TaskModel]) -> TimeInterval {
        return tasks.compactMap { $0.actualDuration }.reduce(0, +)
    }
    
    private func calculatePriorityDistribution(for tasks: [TaskModel]) -> [TaskPriority: Int] {
        var distribution: [TaskPriority: Int] = [:]
        
        for priority in TaskPriority.allCases {
            distribution[priority] = tasks.filter { $0.priority == priority }.count
        }
        
        return distribution
    }
    
    // MARK: - Chart Data Generation
    private func updateChartData() {
        generateWeeklyData()
        generateMonthlyData()
        generateCategoryData()
        generatePriorityData()
    }
    
    private func generateWeeklyData() {
        let calendar = Calendar.current
        let now = Date()
        var data: [ChartDataPoint] = []
        
        for i in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -i, to: now) ?? now
            let dayTasks = tasks.filter { task in
                guard let completedAt = task.completedAt else { return false }
                return calendar.isDate(completedAt, inSameDayAs: date)
            }
            
            data.append(ChartDataPoint(
                date: date,
                value: Double(dayTasks.count),
                label: DateFormatter.weekdayShort.string(from: date)
            ))
        }
        
        weeklyData = data.reversed()
    }
    
    private func generateMonthlyData() {
        let calendar = Calendar.current
        let now = Date()
        var data: [ChartDataPoint] = []
        
        for i in 0..<30 {
            let date = calendar.date(byAdding: .day, value: -i, to: now) ?? now
            let dayTasks = tasks.filter { task in
                guard let completedAt = task.completedAt else { return false }
                return calendar.isDate(completedAt, inSameDayAs: date)
            }
            
            data.append(ChartDataPoint(
                date: date,
                value: Double(dayTasks.count)
            ))
        }
        
        monthlyData = data.reversed()
    }
    
    private func generateCategoryData() {
        var categoryCount: [TaskCategory: Int] = [:]
        
        for category in TaskCategory.allCases {
            categoryCount[category] = tasks.filter { $0.category == category }.count
        }
        
        categoryData = categoryCount.map { category, count in
            ChartDataPoint(
                date: Date(),
                value: Double(count),
                label: category.rawValue
            )
        }.sorted { $0.value > $1.value }
    }
    
    private func generatePriorityData() {
        var priorityCount: [TaskPriority: Int] = [:]
        
        for priority in TaskPriority.allCases {
            priorityCount[priority] = tasks.filter { $0.priority == priority }.count
        }
        
        priorityData = priorityCount.map { priority, count in
            ChartDataPoint(
                date: Date(),
                value: Double(count),
                label: priority.rawValue
            )
        }.sorted { $0.value > $1.value }
    }
    
    // MARK: - Helper Methods
    private func getTasksForPeriod(_ period: TimePeriod) -> [TaskModel] {
        let range = period.dateRange
        return tasks.filter { task in
            guard let completedAt = task.completedAt else { return false }
            return completedAt >= range.start && completedAt < range.end
        }
    }
    
    private func updateMetricsForEvent(_ event: AnalyticsEvent) {
        // Update real-time metrics based on events
        switch event.name {
        case "task_completed":
            // Metrics will be updated in updateAllMetrics()
            break
        case "feature_used":
            trackFeatureUsed(event.parameters["feature"] as? String ?? "unknown")
        default:
            break
        }
    }
    
    // MARK: - Data Generation for Demo
    private func generateInitialData() {
        // Generate some sample data for demonstration
        let calendar = Calendar.current
        let now = Date()
        
        // Generate sample tasks for the past week
        for i in 1...14 {
            let date = calendar.date(byAdding: .day, value: -i, to: now) ?? now
            let taskCount = Int.random(in: 0...5)
            
            for j in 0..<taskCount {
                var sampleTask = TaskModel.sampleTasks.randomElement() ?? TaskModel.sampleTasks[0]
                sampleTask.status = .completed
                sampleTask.completedAt = calendar.date(byAdding: .hour, value: j, to: date)
                sampleTask.actualDuration = TimeInterval.random(in: 900...7200) // 15 min to 2 hours
                
                tasks.append(sampleTask)
            }
        }
        
        updateAllMetrics()
    }
    
    // MARK: - Persistence
    private func saveEvents() {
        if let data = try? JSONEncoder().encode(events) {
            UserDefaults.standard.set(data, forKey: "analytics_events")
        }
    }
    
    private func saveTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: "analytics_tasks")
        }
    }
    
    private func loadStoredData() {
        // Load events
        if let data = UserDefaults.standard.data(forKey: "analytics_events"),
           let decodedEvents = try? JSONDecoder().decode([AnalyticsEvent].self, from: data) {
            events = decodedEvents
        }
        
        // Load tasks
        if let data = UserDefaults.standard.data(forKey: "analytics_tasks"),
           let decodedTasks = try? JSONDecoder().decode([TaskModel].self, from: data) {
            tasks = decodedTasks
        }
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let chartLabel: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()
    
    static let weekdayShort: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter
    }()
}

extension AnalyticsEvent: Codable {
    enum CodingKeys: String, CodingKey {
        case name, timestamp, parameters
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        
        // Handle parameters as a simple dictionary for now
        if let params = try? container.decode([String: String].self, forKey: .parameters) {
            parameters = params
        } else {
            parameters = [:]
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(timestamp, forKey: .timestamp)
        
        // Encode parameters as strings for simplicity
        let stringParams = parameters.mapValues { "\($0)" }
        try container.encode(stringParams, forKey: .parameters)
    }
}
