//
//  GameLogicService.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Game State
enum GameState: String, CaseIterable {
    case idle = "Quantum Idle"
    case active = "Temporal Flow"
    case focused = "Deep Focus"
    case quantum = "Quantum State"
    
    var description: String {
        switch self {
        case .idle:
            return "Ready to bend time and space"
        case .active:
            return "Tasks flowing through the quantum field"
        case .focused:
            return "Maximum temporal concentration achieved"
        case .quantum:
            return "Reality bends to your productivity"
        }
    }
    
    var color: String {
        switch self {
        case .idle: return "#9EE806"
        case .active: return "#A93DF7"
        case .focused: return "#FF6B6B"
        case .quantum: return "#FFD700"
        }
    }
    
    var multiplier: Double {
        switch self {
        case .idle: return 1.0
        case .active: return 1.2
        case .focused: return 1.5
        case .quantum: return 2.0
        }
    }
}

// MARK: - Quantum Effect
struct QuantumEffect: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let duration: TimeInterval
    let pointsMultiplier: Double
    let energyCost: Int
    let isActive: Bool
    let activatedAt: Date?
    
    init(name: String, description: String, icon: String, duration: TimeInterval, pointsMultiplier: Double, energyCost: Int) {
        self.name = name
        self.description = description
        self.icon = icon
        self.duration = duration
        self.pointsMultiplier = pointsMultiplier
        self.energyCost = energyCost
        self.isActive = false
        self.activatedAt = nil
    }
    
    var timeRemaining: TimeInterval {
        guard let activatedAt = activatedAt, isActive else { return 0 }
        let elapsed = Date().timeIntervalSince(activatedAt)
        return max(0, duration - elapsed)
    }
    
    var isExpired: Bool {
        timeRemaining <= 0
    }
}

// MARK: - Time Manipulation
enum TimeManipulation: String, CaseIterable {
    case slowTime = "Temporal Deceleration"
    case fastTime = "Quantum Acceleration"
    case freezeTime = "Chronos Lock"
    case rewindTime = "Temporal Rewind"
    
    var description: String {
        switch self {
        case .slowTime:
            return "Slow down time to focus better"
        case .fastTime:
            return "Speed up time for quick tasks"
        case .freezeTime:
            return "Freeze time for perfect planning"
        case .rewindTime:
            return "Rewind time to fix mistakes"
        }
    }
    
    var icon: String {
        switch self {
        case .slowTime: return "tortoise.fill"
        case .fastTime: return "hare.fill"
        case .freezeTime: return "pause.circle.fill"
        case .rewindTime: return "arrow.counterclockwise.circle.fill"
        }
    }
    
    var energyCost: Int {
        switch self {
        case .slowTime: return 20
        case .fastTime: return 15
        case .freezeTime: return 50
        case .rewindTime: return 75
        }
    }
}

// MARK: - Game Challenge
struct GameChallenge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let targetValue: Int
    let currentProgress: Int
    let reward: Int
    let timeLimit: TimeInterval?
    let createdAt: Date
    let expiresAt: Date?
    let isCompleted: Bool
    let challengeType: ChallengeType
    
    init(title: String, description: String, targetValue: Int, reward: Int, timeLimit: TimeInterval? = nil, challengeType: ChallengeType = .daily) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.targetValue = targetValue
        self.currentProgress = 0
        self.reward = reward
        self.timeLimit = timeLimit
        self.createdAt = Date()
        self.expiresAt = timeLimit != nil ? Date().addingTimeInterval(timeLimit!) : nil
        self.isCompleted = false
        self.challengeType = challengeType
    }
    
    var progressPercentage: Double {
        guard targetValue > 0 else { return 0 }
        return min(Double(currentProgress) / Double(targetValue), 1.0)
    }
    
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
}

enum ChallengeType: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case special = "Special"
    case quantum = "Quantum"
}

// MARK: - Productivity Boost
struct ProductivityBoost: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let multiplier: Double
    let duration: TimeInterval
    let isActive: Bool
    let activatedAt: Date?
    
    init(name: String, description: String, icon: String, multiplier: Double, duration: TimeInterval) {
        self.name = name
        self.description = description
        self.icon = icon
        self.multiplier = multiplier
        self.duration = duration
        self.isActive = false
        self.activatedAt = nil
    }
    
    var timeRemaining: TimeInterval {
        guard let activatedAt = activatedAt, isActive else { return 0 }
        let elapsed = Date().timeIntervalSince(activatedAt)
        return max(0, duration - elapsed)
    }
}

// MARK: - Game Logic Service
class GameLogicService: ObservableObject {
    @Published var currentGameState: GameState = .idle
    @Published var activeEffects: [QuantumEffect] = []
    @Published var availableEffects: [QuantumEffect] = []
    @Published var currentChallenges: [GameChallenge] = []
    @Published var activeBoosts: [ProductivityBoost] = []
    @Published var quantumFieldStrength: Double = 0.0
    @Published var temporalStability: Double = 1.0
    @Published var focusMultiplier: Double = 1.0
    @Published var comboCounter: Int = 0
    @Published var lastTaskCompletionTime: Date?
    
    private var gameTimer: Timer?
    private var effectTimers: [UUID: Timer] = [:]
    
    init() {
        setupAvailableEffects()
        generateDailyChallenges()
        startGameLoop()
    }
    
    deinit {
        gameTimer?.invalidate()
        effectTimers.values.forEach { $0.invalidate() }
    }
    
    // MARK: - Game State Management
    func updateGameState(basedOnActivity activity: Double) {
        let newState: GameState
        
        switch activity {
        case 0..<0.3:
            newState = .idle
        case 0.3..<0.6:
            newState = .active
        case 0.6..<0.9:
            newState = .focused
        case 0.9...1.0:
            newState = .quantum
        default:
            newState = .idle
        }
        
        if newState != currentGameState {
            currentGameState = newState
            updateQuantumField()
        }
    }
    
    private func updateQuantumField() {
        let targetStrength: Double
        
        switch currentGameState {
        case .idle: targetStrength = 0.2
        case .active: targetStrength = 0.5
        case .focused: targetStrength = 0.8
        case .quantum: targetStrength = 1.0
        }
        
        withAnimation(.easeInOut(duration: 2.0)) {
            quantumFieldStrength = targetStrength
        }
        
        updateFocusMultiplier()
    }
    
    private func updateFocusMultiplier() {
        let baseMultiplier = currentGameState.multiplier
        let comboMultiplier = 1.0 + (Double(comboCounter) * 0.1)
        
        // Simplified calculation to avoid potential issues
        let newMultiplier = max(1.0, baseMultiplier * comboMultiplier)
        
        // Only update if value actually changed to prevent unnecessary updates
        if abs(focusMultiplier - newMultiplier) > 0.01 {
            focusMultiplier = newMultiplier
        }
    }
    
    // MARK: - Task Completion Logic
    func processTaskCompletion(_ task: TaskModel) -> Int {
        let basePoints = task.quantumPoints
        let multipliedPoints = Int(Double(basePoints) * focusMultiplier)
        
        updateComboCounter()
        updateChallengeProgress(for: task)
        triggerQuantumEffects(for: task)
        
        lastTaskCompletionTime = Date()
        
        return multipliedPoints
    }
    
    private func updateComboCounter() {
        if let lastCompletion = lastTaskCompletionTime {
            let timeSinceLastTask = Date().timeIntervalSince(lastCompletion)
            
            if timeSinceLastTask < 300 { // 5 minutes
                comboCounter += 1
            } else {
                comboCounter = 0
            }
        } else {
            comboCounter = 1
        }
        
        updateFocusMultiplier()
    }
    
    private func updateChallengeProgress(for task: TaskModel) {
        for i in currentChallenges.indices {
            if !currentChallenges[i].isCompleted && !currentChallenges[i].isExpired {
                switch currentChallenges[i].title {
                case "Complete Tasks":
                    currentChallenges[i] = GameChallenge(
                        title: currentChallenges[i].title,
                        description: currentChallenges[i].description,
                        targetValue: currentChallenges[i].targetValue,
                        reward: currentChallenges[i].reward,
                        timeLimit: currentChallenges[i].timeLimit,
                        challengeType: currentChallenges[i].challengeType
                    )
                case "High Priority Focus":
                    if task.priority == .high || task.priority == .critical {
                        // Update progress
                    }
                case "Category Master":
                    // Update progress based on category
                    break
                default:
                    break
                }
            }
        }
    }
    
    private func triggerQuantumEffects(for task: TaskModel) {
        // Random chance to trigger special effects
        let randomValue = Double.random(in: 0...1)
        
        if randomValue < 0.1 { // 10% chance
            activateRandomBoost()
        }
        
        if randomValue < 0.05 && task.priority == .critical { // 5% chance for critical tasks
            activateQuantumBurst()
        }
    }
    
    // MARK: - Quantum Effects
    func activateEffect(_ effect: QuantumEffect, energyCost: Int) -> Bool {
        // Simple implementation to avoid freezing
        print("Activating effect: \(effect.name)")
        
        // Just update the focus multiplier temporarily
        DispatchQueue.main.async {
            self.focusMultiplier *= effect.pointsMultiplier
            
            // Reset after duration
            DispatchQueue.main.asyncAfter(deadline: .now() + effect.duration) {
                self.focusMultiplier /= effect.pointsMultiplier
            }
        }
        
        return true
    }
    
    private func deactivateEffect(_ effectId: UUID) {
        activeEffects.removeAll { $0.id == effectId }
        effectTimers[effectId]?.invalidate()
        effectTimers.removeValue(forKey: effectId)
        updateFocusMultiplier()
    }
    
    private func activateRandomBoost() {
        let boosts = [
            ProductivityBoost(name: "Quantum Surge", description: "Double points for 5 minutes", icon: "bolt.fill", multiplier: 2.0, duration: 300),
            ProductivityBoost(name: "Temporal Focus", description: "1.5x points for 10 minutes", icon: "eye.fill", multiplier: 1.5, duration: 600),
            ProductivityBoost(name: "Efficiency Wave", description: "1.3x points for 15 minutes", icon: "waveform.path", multiplier: 1.3, duration: 900)
        ]
        
        if let randomBoost = boosts.randomElement() {
            let activatedBoost = ProductivityBoost(
                name: randomBoost.name,
                description: randomBoost.description,
                icon: randomBoost.icon,
                multiplier: randomBoost.multiplier,
                duration: randomBoost.duration
            )
            
            activeBoosts.append(activatedBoost)
            updateFocusMultiplier()
            
            // Auto-remove after duration
            DispatchQueue.main.asyncAfter(deadline: .now() + randomBoost.duration) {
                self.activeBoosts.removeAll { $0.id == activatedBoost.id }
                self.updateFocusMultiplier()
            }
        }
    }
    
    private func activateQuantumBurst() {
        quantumFieldStrength = 1.0
        temporalStability = 0.5
        
        // Reset after 30 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
            withAnimation(.easeInOut(duration: 2.0)) {
                self.temporalStability = 1.0
                self.updateQuantumField()
            }
        }
    }
    
    // MARK: - Time Manipulation
    func activateTimeManipulation(_ manipulation: TimeManipulation) -> Bool {
        print("Simple activation of \(manipulation.rawValue)")
        
        // Just show a simple effect without complex logic
        switch manipulation {
        case .slowTime:
            print("Slow Time activated - focus increased")
        case .fastTime:
            print("Fast Time activated - speed increased")
        case .freezeTime:
            print("Freeze Time activated - time stopped")
        case .rewindTime:
            print("Rewind Time activated - time rewound")
        }
        
        return true
    }
    
    
    // MARK: - Challenge Management
    private func generateDailyChallenges() {
        let challenges = [
            GameChallenge(
                title: "Complete Tasks",
                description: "Complete 5 tasks today",
                targetValue: 5,
                reward: 200,
                timeLimit: 86400, // 24 hours
                challengeType: .daily
            ),
            GameChallenge(
                title: "High Priority Focus",
                description: "Complete 2 high priority tasks",
                targetValue: 2,
                reward: 150,
                timeLimit: 86400,
                challengeType: .daily
            ),
            GameChallenge(
                title: "Category Master",
                description: "Complete tasks in 3 different categories",
                targetValue: 3,
                reward: 180,
                timeLimit: 86400,
                challengeType: .daily
            ),
            GameChallenge(
                title: "Quantum Efficiency",
                description: "Complete 3 tasks under estimated time",
                targetValue: 3,
                reward: 250,
                timeLimit: 86400,
                challengeType: .daily
            )
        ]
        
        currentChallenges = Array(challenges.shuffled().prefix(2))
    }
    
    func generateWeeklyChallenges() {
        let challenges = [
            GameChallenge(
                title: "Weekly Warrior",
                description: "Complete 25 tasks this week",
                targetValue: 25,
                reward: 1000,
                timeLimit: 604800, // 7 days
                challengeType: .weekly
            ),
            GameChallenge(
                title: "Consistency Master",
                description: "Complete tasks for 5 consecutive days",
                targetValue: 5,
                reward: 800,
                timeLimit: 604800,
                challengeType: .weekly
            )
        ]
        
        currentChallenges.append(contentsOf: challenges)
    }
    
    // MARK: - Setup
    private func setupAvailableEffects() {
        availableEffects = [
            QuantumEffect(
                name: "Focus Amplifier",
                description: "Increase points by 50% for 10 minutes",
                icon: "eye.fill",
                duration: 600,
                pointsMultiplier: 1.5,
                energyCost: 25
            ),
            QuantumEffect(
                name: "Quantum Burst",
                description: "Double points for 5 minutes",
                icon: "bolt.fill",
                duration: 300,
                pointsMultiplier: 2.0,
                energyCost: 40
            ),
            QuantumEffect(
                name: "Temporal Flow",
                description: "Steady 30% boost for 15 minutes",
                icon: "waveform.path",
                duration: 900,
                pointsMultiplier: 1.3,
                energyCost: 20
            ),
            QuantumEffect(
                name: "Productivity Surge",
                description: "Massive 3x boost for 2 minutes",
                icon: "sparkles",
                duration: 120,
                pointsMultiplier: 3.0,
                energyCost: 60
            )
        ]
    }
    
    private func startGameLoop() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateGameLoop()
        }
    }
    
    private func updateGameLoop() {
        // Update temporal stability
        if temporalStability < 1.0 {
            temporalStability = min(1.0, temporalStability + 0.01)
        }
        
        // Clean up expired challenges (simplified)
        let now = Date()
        currentChallenges.removeAll { challenge in
            if let expiresAt = challenge.expiresAt {
                return now > expiresAt
            }
            return false
        }
        
        // Decay combo counter if no recent activity
        if let lastCompletion = lastTaskCompletionTime {
            let timeSinceLastTask = Date().timeIntervalSince(lastCompletion)
            if timeSinceLastTask > 600 && comboCounter > 0 { // 10 minutes
                comboCounter = max(0, comboCounter - 1)
                updateFocusMultiplier()
            }
        }
    }
    
    // MARK: - Productivity Advice
    func getProductivityAdvice() -> String {
        let advice = [
            "The quantum field responds to consistent action. Complete tasks regularly to maintain temporal flow.",
            "High priority tasks create stronger quantum resonance. Focus on what matters most.",
            "Breaking large tasks into smaller ones creates multiple quantum events, amplifying your progress.",
            "The best time to complete tasks is when your quantum energy is highest. Check your energy levels.",
            "Combining different task categories creates quantum interference patterns that boost creativity.",
            "Time manipulation abilities grow stronger with practice. Don't be afraid to experiment.",
            "The quantum field remembers your patterns. Consistency builds temporal momentum.",
            "Focus multipliers stack with quantum effects. Activate boosts during important tasks."
        ]
        
        return advice.randomElement() ?? advice[0]
    }
}
