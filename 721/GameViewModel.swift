//
//  GameViewModel.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Game View Model
class GameViewModel: ObservableObject {
    @Published var gameLogic: GameLogicService
    @Published var userSession: UserSession
    @Published var analytics: AnalyticsService
    
    @Published var isGameActive: Bool = false
    @Published var currentTask: TaskModel?
    @Published var taskStartTime: Date?
    @Published var elapsedTime: TimeInterval = 0
    @Published var showQuantumEffects: Bool = true
    @Published var showProductivityTip: Bool = false
    @Published var currentProductivityTip: String = ""
    
    // Animation states
    @Published var quantumParticles: [QuantumParticle] = []
    @Published var showLevelUpAnimation: Bool = false
    @Published var showPointsAnimation: Bool = false
    @Published var animatedPoints: Int = 0
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    init(userSession: UserSession, analytics: AnalyticsService) {
        self.userSession = userSession
        self.analytics = analytics
        self.gameLogic = GameLogicService()
        
        setupBindings()
        startQuantumParticleGeneration()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    // MARK: - Setup
    private func setupBindings() {
        // Update game state based on user activity
        userSession.$stats
            .sink { [weak self] stats in
                let activity = self?.calculateActivityLevel(stats: stats) ?? 0.0
                self?.gameLogic.updateGameState(basedOnActivity: activity)
            }
            .store(in: &cancellables)
        
        // Monitor quantum field strength for visual effects
        gameLogic.$quantumFieldStrength
            .sink { [weak self] strength in
                self?.updateQuantumEffects(strength: strength)
            }
            .store(in: &cancellables)
        
        // Show productivity tips based on game state
        gameLogic.$currentGameState
            .sink { [weak self] state in
                if state == .quantum {
                    self?.showRandomProductivityTip()
                }
            }
            .store(in: &cancellables)
    }
    
    private func calculateActivityLevel(stats: ProductivityStats) -> Double {
        let today = Calendar.current.startOfDay(for: Date())
        let recentActivity = stats.lastActiveDate >= today ? 1.0 : 0.0
        let streakBonus = min(Double(stats.currentStreak) / 7.0, 0.5) // Max 0.5 bonus for 7+ day streak
        let completionRate = min(Double(stats.tasksCompleted) / 50.0, 0.5) // Max 0.5 for 50+ tasks
        
        return min(recentActivity + streakBonus + completionRate, 1.0)
    }
    
    // MARK: - Task Management
    func startTask(_ task: TaskModel) {
        guard !isGameActive else { return }
        
        currentTask = task
        taskStartTime = Date()
        isGameActive = true
        elapsedTime = 0
        
        // Start timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateElapsedTime()
        }
        
        // Track analytics
        analytics.trackTaskStarted(task)
        gameLogic.updateGameState(basedOnActivity: 0.8) // High activity when starting task
        
        // Consume quantum energy
        _ = userSession.consumeQuantumEnergy(5)
    }
    
    func completeCurrentTask() {
        guard let task = currentTask, let startTime = taskStartTime else { return }
        
        let actualDuration = Date().timeIntervalSince(startTime)
        var completedTask = task
        completedTask.actualDuration = actualDuration
        completedTask.markCompleted()
        
        // Process completion through game logic
        let earnedPoints = gameLogic.processTaskCompletion(completedTask)
        
        // Update user session
        userSession.completeTask(completedTask)
        userSession.addQuantumPoints(earnedPoints)
        
        // Track analytics
        analytics.trackTaskCompletion(completedTask)
        
        // Show points animation
        showPointsEarnedAnimation(points: earnedPoints)
        
        // Check for level up
        checkForLevelUp()
        
        // Reset task state
        stopCurrentTask()
        
        // Generate quantum particles
        generateQuantumBurst(intensity: Double(earnedPoints) / 100.0)
    }
    
    func pauseCurrentTask() {
        guard isGameActive else { return }
        
        timer?.invalidate()
        isGameActive = false
        gameLogic.updateGameState(basedOnActivity: 0.3) // Medium activity when paused
    }
    
    func resumeCurrentTask() {
        guard !isGameActive, currentTask != nil else { return }
        
        isGameActive = true
        
        // Resume timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateElapsedTime()
        }
        
        gameLogic.updateGameState(basedOnActivity: 0.8) // High activity when resumed
    }
    
    func stopCurrentTask() {
        timer?.invalidate()
        currentTask = nil
        taskStartTime = nil
        isGameActive = false
        elapsedTime = 0
        gameLogic.updateGameState(basedOnActivity: 0.2) // Low activity when stopped
    }
    
    private func updateElapsedTime() {
        guard let startTime = taskStartTime else { return }
        elapsedTime = Date().timeIntervalSince(startTime)
    }
    
    // MARK: - Quantum Effects
    func activateQuantumEffect(_ effect: QuantumEffect) -> Bool {
        let success = gameLogic.activateEffect(effect, energyCost: effect.energyCost)
        
        if success {
            _ = userSession.consumeQuantumEnergy(effect.energyCost)
            generateQuantumBurst(intensity: 0.8)
            analytics.trackFeatureUsed("quantum_effect_\(effect.name)")
        }
        
        return success
    }
    
    func activateTimeManipulation(_ manipulation: TimeManipulation) -> Bool {
        print("=== TIME MANIPULATION START ===")
        print("Manipulation: \(manipulation.rawValue)")
        print("Energy cost: \(manipulation.energyCost)")
        print("Available energy: \(userSession.availableQuantumEnergy)")
        
        // Check energy without calling any other methods
        guard userSession.availableQuantumEnergy >= manipulation.energyCost else {
            print("Not enough energy - returning false")
            return false
        }
        
        // Consume energy directly
        userSession.availableQuantumEnergy -= manipulation.energyCost
        print("Energy consumed. New energy: \(userSession.availableQuantumEnergy)")
        
        print("=== TIME MANIPULATION SUCCESS ===")
        return true
    }
    
    private func updateQuantumEffects(strength: Double) {
        showQuantumEffects = strength > 0.3 // Always show effects when field is strong
        
        if showQuantumEffects {
            let particleCount = Int(strength * 10)
            generateQuantumParticles(count: particleCount)
        }
    }
    
    // MARK: - Animations
    private func showPointsEarnedAnimation(points: Int) {
        animatedPoints = points
        showPointsAnimation = true
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            // Animation will be handled in the view
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.showPointsAnimation = false
        }
    }
    
    private func checkForLevelUp() {
        let currentLevel = userSession.currentLevel
        let newLevel = calculateLevel(points: userSession.totalQuantumPoints)
        
        if newLevel != currentLevel {
            showLevelUpAnimation = true
            generateLevelUpEffect()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                self.showLevelUpAnimation = false
            }
        }
    }
    
    private func calculateLevel(points: Int) -> UserLevel {
        for level in UserLevel.allCases.reversed() {
            if points >= level.requiredPoints {
                return level
            }
        }
        return .novice
    }
    
    private func generateLevelUpEffect() {
        generateQuantumBurst(intensity: 1.0)
        
        // Add special level-up particles
        for _ in 0..<20 {
            let particle = QuantumParticle(
                position: CGPoint(x: CGFloat.random(in: 0...400), y: CGFloat.random(in: 0...800)),
                velocity: CGPoint(x: CGFloat.random(in: -50...50), y: CGFloat.random(in: -100...0)),
                color: Color(hex: "#FFD700") ?? .yellow,
                size: CGFloat.random(in: 8...15),
                lifespan: 3.0
            )
            quantumParticles.append(particle)
        }
    }
    
    private func generateQuantumBurst(intensity: Double) {
        let particleCount = Int(intensity * 15)
        
        for _ in 0..<particleCount {
            let particle = QuantumParticle(
                position: CGPoint(x: CGFloat.random(in: 0...400), y: CGFloat.random(in: 0...800)),
                velocity: CGPoint(x: CGFloat.random(in: -100...100), y: CGFloat.random(in: -100...100)),
                color: [Color(hex: "#A93DF7") ?? .purple, Color(hex: "#9EE806") ?? .green, Color(hex: "#FF6B6B") ?? .red].randomElement() ?? .purple,
                size: CGFloat.random(in: 3...8),
                lifespan: 2.0
            )
            quantumParticles.append(particle)
        }
    }
    
    private func generateTimeManipulationEffect(_ manipulation: TimeManipulation) {
        print("Generating effect for \(manipulation.rawValue)")
        // Simplified - just add a few particles without complex logic
        let color = Color(hex: "#A93DF7") ?? .purple
        
        for _ in 0..<5 { // Reduced number
            let particle = QuantumParticle(
                position: CGPoint(x: 200, y: 400), // Fixed position
                velocity: CGPoint(x: CGFloat.random(in: -30...30), y: CGFloat.random(in: -30...30)),
                color: color,
                size: 5.0, // Fixed size
                lifespan: 1.0 // Shorter lifespan
            )
            quantumParticles.append(particle)
        }
        print("Effect generated successfully")
    }
    
    private func startQuantumParticleGeneration() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            DispatchQueue.main.async {
                self.updateQuantumParticles()
                
                if self.showQuantumEffects && self.gameLogic.quantumFieldStrength > 0.3 {
                    self.generateQuantumParticles(count: 1)
                }
            }
        }
    }
    
    private func generateQuantumParticles(count: Int) {
        for _ in 0..<count {
            let particle = QuantumParticle(
                position: CGPoint(x: CGFloat.random(in: 0...400), y: CGFloat.random(in: 0...800)),
                velocity: CGPoint(x: CGFloat.random(in: -30...30), y: CGFloat.random(in: -30...30)),
                color: Color(hex: "#A93DF7") ?? .purple,
                size: CGFloat.random(in: 2...5),
                lifespan: 1.5
            )
            quantumParticles.append(particle)
        }
    }
    
    private func updateQuantumParticles() {
        // Update particle positions and remove expired ones
        quantumParticles = quantumParticles.compactMap { particle in
            var updatedParticle = particle
            updatedParticle.update()
            
            return updatedParticle.isAlive ? updatedParticle : nil
        }
        
        // Limit particle count to prevent performance issues
        if quantumParticles.count > 50 {
            quantumParticles = Array(quantumParticles.suffix(30))
        }
    }
    
    // MARK: - Productivity Tips
    private func showRandomProductivityTip() {
        currentProductivityTip = gameLogic.getProductivityAdvice()
        showProductivityTip = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            self.showProductivityTip = false
        }
    }
    
    // MARK: - Utility Methods
    func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        let seconds = Int(timeInterval) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    func getEstimatedTimeRemaining() -> TimeInterval? {
        guard let task = currentTask else { return nil }
        return max(0, task.estimatedDuration - elapsedTime)
    }
    
    func getProgressPercentage() -> Double {
        guard let task = currentTask else { return 0.0 }
        return min(elapsedTime / task.estimatedDuration, 1.0)
    }
}

// MARK: - Quantum Particle
struct QuantumParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGPoint
    let color: Color
    let size: CGFloat
    let createdAt: Date
    let lifespan: TimeInterval
    
    init(position: CGPoint, velocity: CGPoint, color: Color, size: CGFloat, lifespan: TimeInterval) {
        self.position = position
        self.velocity = velocity
        self.color = color
        self.size = size
        self.lifespan = lifespan
        self.createdAt = Date()
    }
    
    var isAlive: Bool {
        Date().timeIntervalSince(createdAt) < lifespan
    }
    
    var opacity: Double {
        let elapsed = Date().timeIntervalSince(createdAt)
        let remaining = max(0, lifespan - elapsed)
        return remaining / lifespan
    }
    
    mutating func update() {
        position.x += velocity.x * 0.016 // Assuming 60fps
        position.y += velocity.y * 0.016
        
        // Add some physics
        velocity.y += 20 * 0.016 // Gravity
        velocity.x *= 0.99 // Air resistance
        velocity.y *= 0.99
    }
}

