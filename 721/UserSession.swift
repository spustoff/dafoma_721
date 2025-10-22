//
//  UserSession.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - User Level
enum UserLevel: String, CaseIterable, Codable {
    case novice = "Quantum Novice"
    case apprentice = "Time Apprentice"
    case adept = "Temporal Adept"
    case master = "Quantum Master"
    case grandmaster = "Chronos Guardian"
    
    var requiredPoints: Int {
        switch self {
        case .novice: return 0
        case .apprentice: return 500
        case .adept: return 1500
        case .master: return 3500
        case .grandmaster: return 7500
        }
    }
    
    var icon: String {
        switch self {
        case .novice: return "star.fill"
        case .apprentice: return "star.circle.fill"
        case .adept: return "sparkles"
        case .master: return "crown.fill"
        case .grandmaster: return "infinity"
        }
    }
    
    var color: String {
        switch self {
        case .novice: return "#9EE806"
        case .apprentice: return "#A93DF7"
        case .adept: return "#FF6B6B"
        case .master: return "#FFD700"
        case .grandmaster: return "#FF3B30"
        }
    }
}

// MARK: - Achievement
struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let points: Int
    let unlockedAt: Date?
    let isUnlocked: Bool
    
    init(title: String, description: String, icon: String, points: Int, isUnlocked: Bool = false) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.icon = icon
        self.points = points
        self.isUnlocked = isUnlocked
        self.unlockedAt = isUnlocked ? Date() : nil
    }
}

// MARK: - Daily Challenge
struct DailyChallenge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let targetValue: Int
    let currentProgress: Int
    let points: Int
    let expiresAt: Date
    let isCompleted: Bool
    
    var progressPercentage: Double {
        guard targetValue > 0 else { return 0 }
        return min(Double(currentProgress) / Double(targetValue), 1.0)
    }
    
    init(title: String, description: String, targetValue: Int, points: Int) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.targetValue = targetValue
        self.currentProgress = 0
        self.points = points
        self.expiresAt = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        self.isCompleted = false
    }
}

// MARK: - Productivity Stats
struct ProductivityStats: Codable {
    var tasksCompleted: Int
    var totalPoints: Int
    var currentStreak: Int
    var longestStreak: Int
    var averageTaskDuration: TimeInterval
    var totalTimeSpent: TimeInterval
    var lastActiveDate: Date
    var weeklyGoal: Int
    var monthlyGoal: Int
    
    init() {
        self.tasksCompleted = 0
        self.totalPoints = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.averageTaskDuration = 0
        self.totalTimeSpent = 0
        self.lastActiveDate = Date()
        self.weeklyGoal = 10
        self.monthlyGoal = 50
    }
}

// MARK: - User Session
class UserSession: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    @Published var username: String
    @Published var currentLevel: UserLevel
    @Published var totalQuantumPoints: Int
    @Published var availableQuantumEnergy: Int
    @Published var maxQuantumEnergy: Int
    @Published var lastEnergyRefresh: Date
    @Published var stats: ProductivityStats
    @Published var achievements: [Achievement]
    @Published var dailyChallenges: [DailyChallenge]
    @Published var unlockedFeatures: Set<String>
    @Published var preferences: UserPreferences
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.username = UserDefaults.standard.string(forKey: "username") ?? "Quantum Explorer"
        self.totalQuantumPoints = UserDefaults.standard.integer(forKey: "totalQuantumPoints")
        self.availableQuantumEnergy = UserDefaults.standard.integer(forKey: "availableQuantumEnergy")
        self.maxQuantumEnergy = 100
        self.lastEnergyRefresh = UserDefaults.standard.object(forKey: "lastEnergyRefresh") as? Date ?? Date()
        
        // Initialize stats
        if let statsData = UserDefaults.standard.data(forKey: "productivityStats"),
           let decodedStats = try? JSONDecoder().decode(ProductivityStats.self, from: statsData) {
            self.stats = decodedStats
        } else {
            self.stats = ProductivityStats()
        }
        
        // Initialize achievements
        if let achievementsData = UserDefaults.standard.data(forKey: "achievements"),
           let decodedAchievements = try? JSONDecoder().decode([Achievement].self, from: achievementsData) {
            self.achievements = decodedAchievements
        } else {
            self.achievements = Achievement.defaultAchievements
        }
        
        // Initialize daily challenges
        self.dailyChallenges = DailyChallenge.generateDailyChallenges()
        
        // Initialize unlocked features
        if let featuresData = UserDefaults.standard.data(forKey: "unlockedFeatures"),
           let decodedFeatures = try? JSONDecoder().decode(Set<String>.self, from: featuresData) {
            self.unlockedFeatures = decodedFeatures
        } else {
            self.unlockedFeatures = ["basic_tasks", "daily_challenges"]
        }
        
        // Initialize preferences
        if let preferencesData = UserDefaults.standard.data(forKey: "userPreferences"),
           let decodedPreferences = try? JSONDecoder().decode(UserPreferences.self, from: preferencesData) {
            self.preferences = decodedPreferences
        } else {
            self.preferences = UserPreferences()
        }
        
        // Initialize current level with default value first
        self.currentLevel = .novice
        
        // Then determine actual current level
        self.currentLevel = Self.calculateLevel(points: self.totalQuantumPoints)
        
        // Set default energy if first launch
        if availableQuantumEnergy == 0 {
            availableQuantumEnergy = maxQuantumEnergy
        }
        
        // Refresh energy if needed
        refreshQuantumEnergy()
        
        // Setup preferences change observer
        setupPreferencesObserver()
    }
    
    private func setupPreferencesObserver() {
        // Save preferences when they change
        $preferences
            .dropFirst() // Skip initial value
            .sink { [weak self] _ in
                self?.saveToUserDefaults()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Level Calculation
    private static func calculateLevel(points: Int) -> UserLevel {
        for level in UserLevel.allCases.reversed() {
            if points >= level.requiredPoints {
                return level
            }
        }
        return .novice
    }
    
    // MARK: - Quantum Energy Management
    func refreshQuantumEnergy() {
        let now = Date()
        let timeSinceLastRefresh = now.timeIntervalSince(lastEnergyRefresh)
        let hoursElapsed = Int(timeSinceLastRefresh / 3600)
        
        if hoursElapsed > 0 {
            let energyToAdd = min(hoursElapsed * 10, maxQuantumEnergy - availableQuantumEnergy)
            availableQuantumEnergy += energyToAdd
            lastEnergyRefresh = now
            saveToUserDefaults()
        }
    }
    
    func consumeQuantumEnergy(_ amount: Int) -> Bool {
        guard availableQuantumEnergy >= amount else { return false }
        availableQuantumEnergy -= amount
        saveToUserDefaults()
        return true
    }
    
    // MARK: - Points and Progress
    func addQuantumPoints(_ points: Int) {
        totalQuantumPoints += points
        let newLevel = Self.calculateLevel(points: totalQuantumPoints)
        
        if newLevel != currentLevel {
            currentLevel = newLevel
            unlockLevelFeatures(for: newLevel)
        }
        
        checkAchievements()
        saveToUserDefaults()
    }
    
    func completeTask(_ task: TaskModel) {
        stats.tasksCompleted += 1
        stats.totalPoints += task.completionBonus
        
        if let duration = task.actualDuration {
            stats.totalTimeSpent += duration
            stats.averageTaskDuration = stats.totalTimeSpent / Double(stats.tasksCompleted)
        }
        
        updateStreak()
        addQuantumPoints(task.completionBonus)
        updateDailyChallenges(for: task)
        saveToUserDefaults()
    }
    
    private func updateStreak() {
        let calendar = Calendar.current
        let today = Date()
        
        if calendar.isDate(stats.lastActiveDate, inSameDayAs: today) {
            // Already active today, no change to streak
            return
        } else if calendar.isDate(stats.lastActiveDate, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: today) ?? today) {
            // Active yesterday, continue streak
            stats.currentStreak += 1
        } else {
            // Streak broken, reset
            stats.currentStreak = 1
        }
        
        stats.longestStreak = max(stats.longestStreak, stats.currentStreak)
        stats.lastActiveDate = today
    }
    
    private func updateDailyChallenges(for task: TaskModel) {
        // Update daily challenges based on completed task
        for i in dailyChallenges.indices {
            switch dailyChallenges[i].title {
            case "Complete Tasks":
                dailyChallenges[i] = DailyChallenge(
                    title: dailyChallenges[i].title,
                    description: dailyChallenges[i].description,
                    targetValue: dailyChallenges[i].targetValue,
                    points: dailyChallenges[i].points
                )
            default:
                break
            }
        }
    }
    
    // MARK: - Achievements
    private func checkAchievements() {
        for i in achievements.indices {
            if !achievements[i].isUnlocked {
                let shouldUnlock = checkAchievementCondition(achievements[i])
                if shouldUnlock {
                    achievements[i] = Achievement(
                        title: achievements[i].title,
                        description: achievements[i].description,
                        icon: achievements[i].icon,
                        points: achievements[i].points,
                        isUnlocked: true
                    )
                }
            }
        }
    }
    
    private func checkAchievementCondition(_ achievement: Achievement) -> Bool {
        switch achievement.title {
        case "First Steps":
            return stats.tasksCompleted >= 1
        case "Getting Started":
            return stats.tasksCompleted >= 5
        case "Productive":
            return stats.tasksCompleted >= 25
        case "Streak Master":
            return stats.currentStreak >= 7
        case "Point Collector":
            return totalQuantumPoints >= 1000
        default:
            return false
        }
    }
    
    // MARK: - Feature Unlocking
    private func unlockLevelFeatures(for level: UserLevel) {
        switch level {
        case .novice:
            unlockedFeatures.insert("basic_tasks")
        case .apprentice:
            unlockedFeatures.insert("categories")
            unlockedFeatures.insert("priorities")
        case .adept:
            unlockedFeatures.insert("analytics")
            unlockedFeatures.insert("time_tracking")
        case .master:
            unlockedFeatures.insert("advanced_challenges")
            unlockedFeatures.insert("custom_goals")
        case .grandmaster:
            unlockedFeatures.insert("quantum_mode")
            unlockedFeatures.insert("time_manipulation")
        }
    }
    
    // MARK: - Onboarding
    func completeOnboarding(username: String) {
        self.username = username
        self.hasCompletedOnboarding = true
        saveToUserDefaults()
    }
    
    // MARK: - Profile Management
    func resetProfile() {
        // Reset all user data to defaults
        self.hasCompletedOnboarding = false
        self.username = "Quantum Explorer"
        self.currentLevel = .novice
        self.totalQuantumPoints = 0
        self.availableQuantumEnergy = maxQuantumEnergy
        self.lastEnergyRefresh = Date()
        self.stats = ProductivityStats()
        self.achievements = Achievement.defaultAchievements
        self.dailyChallenges = DailyChallenge.generateDailyChallenges()
        self.unlockedFeatures = ["basic_tasks", "daily_challenges"]
        self.preferences = UserPreferences()
        
        // Clear all UserDefaults
        clearAllUserDefaults()
        
        // Save fresh state
        saveToUserDefaults()
    }
    
    func deleteProfile() {
        // Clear all data and reset to initial state
        clearAllUserDefaults()
        
        // Reset to initial values
        self.hasCompletedOnboarding = false
        self.username = "Quantum Explorer"
        self.currentLevel = .novice
        self.totalQuantumPoints = 0
        self.availableQuantumEnergy = maxQuantumEnergy
        self.lastEnergyRefresh = Date()
        self.stats = ProductivityStats()
        self.achievements = Achievement.defaultAchievements
        self.dailyChallenges = DailyChallenge.generateDailyChallenges()
        self.unlockedFeatures = ["basic_tasks", "daily_challenges"]
        self.preferences = UserPreferences()
    }
    
    private func clearAllUserDefaults() {
        let keys = [
            "hasCompletedOnboarding",
            "username",
            "totalQuantumPoints",
            "availableQuantumEnergy",
            "lastEnergyRefresh",
            "productivityStats",
            "achievements",
            "unlockedFeatures",
            "userPreferences",
            "user_tasks",
            "analytics_events",
            "analytics_tasks"
        ]
        
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
    
    // MARK: - Persistence
    private func saveToUserDefaults() {
        UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.set(username, forKey: "username")
        UserDefaults.standard.set(totalQuantumPoints, forKey: "totalQuantumPoints")
        UserDefaults.standard.set(availableQuantumEnergy, forKey: "availableQuantumEnergy")
        UserDefaults.standard.set(lastEnergyRefresh, forKey: "lastEnergyRefresh")
        
        if let statsData = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(statsData, forKey: "productivityStats")
        }
        
        if let achievementsData = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(achievementsData, forKey: "achievements")
        }
        
        if let featuresData = try? JSONEncoder().encode(unlockedFeatures) {
            UserDefaults.standard.set(featuresData, forKey: "unlockedFeatures")
        }
        
        if let preferencesData = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(preferencesData, forKey: "userPreferences")
        }
    }
}

// MARK: - User Preferences
struct UserPreferences: Codable {
    var preferredWorkingHours: ClosedRange<Int>
    var autoStartTasks: Bool
    
    init() {
        self.preferredWorkingHours = 9...17
        self.autoStartTasks = false
    }
}

// MARK: - Extensions
extension Achievement {
    static let defaultAchievements: [Achievement] = [
        Achievement(title: "First Steps", description: "Complete your first task", icon: "star.fill", points: 50),
        Achievement(title: "Getting Started", description: "Complete 5 tasks", icon: "star.circle.fill", points: 100),
        Achievement(title: "Productive", description: "Complete 25 tasks", icon: "sparkles", points: 250),
        Achievement(title: "Streak Master", description: "Maintain a 7-day streak", icon: "flame.fill", points: 300),
        Achievement(title: "Point Collector", description: "Earn 1000 quantum points", icon: "crown.fill", points: 500),
        Achievement(title: "Time Master", description: "Complete 10 tasks ahead of schedule", icon: "clock.fill", points: 200),
        Achievement(title: "Category Explorer", description: "Complete tasks in all categories", icon: "grid.circle.fill", points: 150),
        Achievement(title: "Quantum Adept", description: "Reach Temporal Adept level", icon: "infinity", points: 1000)
    ]
}

extension DailyChallenge {
    static func generateDailyChallenges() -> [DailyChallenge] {
        let challenges = [
            DailyChallenge(title: "Complete Tasks", description: "Complete 3 tasks today", targetValue: 3, points: 100),
            DailyChallenge(title: "Time Efficient", description: "Complete 2 tasks under estimated time", targetValue: 2, points: 150),
            DailyChallenge(title: "Category Master", description: "Complete tasks in 3 different categories", targetValue: 3, points: 120),
            DailyChallenge(title: "Priority Focus", description: "Complete 1 high priority task", targetValue: 1, points: 80)
        ]
        
        return Array(challenges.shuffled().prefix(2))
    }
}
