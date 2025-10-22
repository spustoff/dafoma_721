//
//  GameDashboard.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import SwiftUI

// MARK: - Game Dashboard
struct GameDashboard: View {
    @ObservedObject var gameViewModel: GameViewModel
    @ObservedObject var userSession: UserSession
    @State private var showQuantumEffects = true
    @State private var showTimeManipulation = false
    @State private var selectedEffect: QuantumEffect?
    @State private var showProductivityTip = false
    @State private var selectedTabIndex = 0
    @State private var showAllEffects = false
    
    var body: some View {
        ZStack {
            // Background
            quantumBackground
            
            // Quantum particles
            if showQuantumEffects {
                QuantumParticleSystemView(
                    fieldStrength: gameViewModel.gameLogic.quantumFieldStrength,
                    particles: gameViewModel.quantumParticles
                )
                .ignoresSafeArea()
            }
            
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    dashboardHeader
                    
                    // Current Task Section
                    if gameViewModel.isGameActive, let currentTask = gameViewModel.currentTask {
                        currentTaskSection(currentTask)
                    }
                    
                    // Quantum Field Status
                    quantumFieldSection
                    
                    // Active Effects
                    if !gameViewModel.gameLogic.activeEffects.isEmpty {
                        activeEffectsSection
                    }
                    
                    // Available Quantum Effects
                    quantumEffectsSection
                    
                    // Time Manipulation
                    timeManipulationSection
                    
                    // Daily Challenges
                    dailyChallengesSection
                    
                    // Productivity Insights
                    productivityInsightsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .sheet(item: $selectedEffect) { effect in
            QuantumEffectDetailView(effect: effect, gameViewModel: gameViewModel)
        }
        .sheet(isPresented: $showTimeManipulation) {
            TimeManipulationView(gameViewModel: gameViewModel)
        }
        .sheet(isPresented: $showAllEffects) {
            AllQuantumEffectsView(gameViewModel: gameViewModel)
        }
        .alert("Productivity Tip", isPresented: $showProductivityTip) {
            Button("Got it!") { }
        } message: {
            Text(gameViewModel.currentProductivityTip)
        }
        .onReceive(gameViewModel.$showProductivityTip) { show in
            showProductivityTip = show
        }
    }
    
    // MARK: - Background
    private var quantumBackground: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: [
                    Color(hex: "#190127") ?? .black,
                    Color(hex: "#2A0845") ?? .purple.opacity(0.3),
                    Color(hex: "#190127") ?? .black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Quantum field overlay
            RadialGradient(
                colors: [
                    Color(hex: "#A93DF7")?.opacity(gameViewModel.gameLogic.quantumFieldStrength * 0.3) ?? .clear,
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 2.0), value: gameViewModel.gameLogic.quantumFieldStrength)
        }
    }
    
    // MARK: - Header
    private var dashboardHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back,")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(userSession.username)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // User level and points
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: userSession.currentLevel.icon)
                            .foregroundColor(Color(hex: userSession.currentLevel.color) ?? .purple)
                        
                        Text(userSession.currentLevel.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    Text("\(userSession.totalQuantumPoints) QP")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: "#9EE806") ?? .green)
                }
            }
            
            // Quantum energy bar
            quantumEnergyBar
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "#A93DF7") ?? .purple, lineWidth: 1)
                )
        )
    }
    
    private var quantumEnergyBar: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Quantum Energy")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                Text("\(userSession.availableQuantumEnergy)/\(userSession.maxQuantumEnergy)")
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
                            width: geometry.size.width * (Double(userSession.availableQuantumEnergy) / Double(userSession.maxQuantumEnergy)),
                            height: 8
                        )
                        .animation(.easeInOut(duration: 0.5), value: userSession.availableQuantumEnergy)
                }
            }
            .frame(height: 8)
        }
    }
    
    // MARK: - Current Task Section
    private func currentTaskSection(_ task: TaskModel) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Current Task")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text(gameViewModel.gameLogic.currentGameState.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: gameViewModel.gameLogic.currentGameState.color) ?? .white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.1))
                    )
            }
            
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(task.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                            .multilineTextAlignment(.leading)
                        
                        Text(task.description)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(gameViewModel.formatTime(gameViewModel.elapsedTime))
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
                        
                        if let remaining = gameViewModel.getEstimatedTimeRemaining() {
                            Text("~\(gameViewModel.formatTime(remaining)) left")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(hex: "#A93DF7") ?? .purple)
                            .frame(
                                width: geometry.size.width * gameViewModel.getProgressPercentage(),
                                height: 6
                            )
                            .animation(.linear(duration: 1.0), value: gameViewModel.getProgressPercentage())
                    }
                }
                .frame(height: 6)
                
                // Control buttons
                HStack(spacing: 8) {
                    if gameViewModel.isGameActive {
                        Button("Pause") {
                            gameViewModel.pauseCurrentTask()
                        }
                        .buttonStyle(CompactQuantumButtonStyle())
                        .frame(maxWidth: .infinity)
                    } else {
                        Button("Resume") {
                            gameViewModel.resumeCurrentTask()
                        }
                        .buttonStyle(CompactQuantumButtonStyle())
                        .frame(maxWidth: .infinity)
                    }
                    
                    Button("Complete") {
                        gameViewModel.completeCurrentTask()
                    }
                    .buttonStyle(CompactQuantumButtonStyle())
                    .frame(maxWidth: .infinity)
                    
                    Button("Stop") {
                        gameViewModel.stopCurrentTask()
                    }
                    .buttonStyle(CompactDangerButtonStyle())
                    .frame(maxWidth: .infinity)
                }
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
    }
    
    // MARK: - Quantum Field Section
    private var quantumFieldSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Quantum Field")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(Int(gameViewModel.gameLogic.quantumFieldStrength * 100))%")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
            }
            
            VStack(spacing: 12) {
                // Field strength visualization
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 2)
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .trim(from: 0, to: gameViewModel.gameLogic.quantumFieldStrength)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#A93DF7") ?? .purple,
                                    Color(hex: "#9EE806") ?? .green
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.0), value: gameViewModel.gameLogic.quantumFieldStrength)
                    
                    VStack(spacing: 4) {
                        Image(systemName: "waveform.path")
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                        
                        Text(gameViewModel.gameLogic.currentGameState.rawValue)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                }
                
                Text(gameViewModel.gameLogic.currentGameState.description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                // Multiplier info
                HStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("Focus Multiplier")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("\(gameViewModel.gameLogic.focusMultiplier, specifier: "%.1f")x")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    }
                    
                    VStack(spacing: 4) {
                        Text("Combo")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("\(gameViewModel.gameLogic.comboCounter)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                    }
                    
                    VStack(spacing: 4) {
                        Text("Stability")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("\(Int(gameViewModel.gameLogic.temporalStability * 100))%")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    // MARK: - Active Effects Section
    private var activeEffectsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Active Effects")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(gameViewModel.gameLogic.activeEffects) { effect in
                    ActiveEffectCard(effect: effect)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    // MARK: - Quantum Effects Section
    private var quantumEffectsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Quantum Effects")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All Effects") {
                    showAllEffects = true
                }
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(gameViewModel.gameLogic.availableEffects.prefix(4)) { effect in
                    QuantumEffectCard(effect: effect) {
                        selectedEffect = effect
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    // MARK: - Time Manipulation Section
    private var timeManipulationSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Time Manipulation")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("Advanced") {
                    showTimeManipulation = true
                }
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
            }
            
            HStack(spacing: 12) {
                ForEach(TimeManipulation.allCases.prefix(2), id: \.rawValue) { manipulation in
                    TimeManipulationButton(manipulation: manipulation) {
                        _ = gameViewModel.activateTimeManipulation(manipulation)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    // MARK: - Daily Challenges Section
    private var dailyChallengesSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Daily Challenges")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(gameViewModel.gameLogic.currentChallenges.prefix(2)) { challenge in
                    DailyChallengeCard(challenge: challenge)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    // MARK: - Productivity Insights Section
    private var productivityInsightsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Productivity Insights")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("Tap Analytics tab for more →")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            HStack(spacing: 16) {
                InsightCard(
                    title: "Today's Tasks",
                    value: "\(userSession.stats.tasksCompleted)",
                    icon: "checkmark.circle.fill",
                    color: "#9EE806"
                )
                
                InsightCard(
                    title: "Current Streak",
                    value: "\(userSession.stats.currentStreak)",
                    icon: "flame.fill",
                    color: "#A93DF7"
                )
                
                InsightCard(
                    title: "Total Points",
                    value: "\(userSession.totalQuantumPoints)",
                    icon: "star.fill",
                    color: "#FFD700"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
}

// MARK: - Supporting Views
struct QuantumParticleSystemView: View {
    let fieldStrength: Double
    let particles: [QuantumParticle]
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
                    .animation(.linear(duration: 0.1), value: particle.position)
            }
        }
    }
}

struct ActiveEffectCard: View {
    let effect: QuantumEffect
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: effect.icon)
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                
                Spacer()
                
                Text("\(Int(effect.timeRemaining))s")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(effect.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text("\(effect.pointsMultiplier, specifier: "%.1f")x multiplier")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: "#A93DF7") ?? .purple)
                        .frame(
                            width: geometry.size.width * (effect.timeRemaining / effect.duration),
                            height: 4
                        )
                        .animation(.linear(duration: 1.0), value: effect.timeRemaining)
                }
            }
            .frame(height: 4)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#A93DF7") ?? .purple, lineWidth: 1)
                )
        )
    }
}

struct QuantumEffectCard: View {
    let effect: QuantumEffect
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: effect.icon)
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                    .frame(height: 30) // Fixed icon height
                
                VStack(spacing: 4) {
                    Text(effect.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .frame(height: 36) // Fixed text height
                    
                    Text("\(effect.energyCost) Energy")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
                
                Text("\(effect.pointsMultiplier, specifier: "%.1f")x")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    .frame(height: 20) // Fixed multiplier height
            }
            .frame(minHeight: 140) // Fixed minimum height
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TimeManipulationButton: View {
    let manipulation: TimeManipulation
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: manipulation.icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    .frame(height: 24) // Fixed icon height
                
                Text(manipulation.rawValue.components(separatedBy: " ").first ?? "")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(height: 16) // Fixed text height
                
                Text("\(manipulation.energyCost) Energy")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
                    .frame(height: 12) // Fixed energy text height
            }
            .frame(maxWidth: .infinity, minHeight: 80) // Fixed minimum height
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DailyChallengeCard: View {
    let challenge: GameChallenge
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(challenge.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Text(challenge.description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(challenge.currentProgress)/\(challenge.targetValue)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    .lineLimit(1)
                
                Text("\(challenge.reward) QP")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            }
            .frame(minWidth: 60)
        }
        .frame(minHeight: 60) // Fixed minimum height
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let icon: String
    let color: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: color) ?? .white)
                .frame(height: 24) // Fixed icon height
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: 22) // Fixed value height
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.center)
                .frame(height: 32) // Fixed title height
        }
        .frame(maxWidth: .infinity, minHeight: 100) // Fixed minimum height
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

// MARK: - Detail Views
struct QuantumEffectDetailView: View {
    let effect: QuantumEffect
    let gameViewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Effect icon and name
                VStack(spacing: 16) {
                    Image(systemName: effect.icon)
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                    
                    Text(effect.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(effect.description)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                // Effect stats
                VStack(spacing: 16) {
                    HStack {
                        Text("Duration:")
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("\(Int(effect.duration / 60)) minutes")
                            .foregroundColor(.white)
                    }
                    
                    HStack {
                        Text("Points Multiplier:")
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("\(effect.pointsMultiplier, specifier: "%.1f")x")
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    }
                    
                    HStack {
                        Text("Energy Cost:")
                            .foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("\(effect.energyCost)")
                            .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                )
                
                Spacer()
                
                // Activate button
                Button("Activate Effect") {
                    if gameViewModel.activateQuantumEffect(effect) {
                        dismiss()
                    }
                }
                .buttonStyle(PrimaryQuantumButtonStyle())
                .disabled(gameViewModel.userSession.availableQuantumEnergy < effect.energyCost)
            }
            .padding(20)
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
            .navigationTitle("Quantum Effect")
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
    }
}

struct TimeManipulationView: View {
    let gameViewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Master the flow of time itself")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.top, 20)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    ForEach(TimeManipulation.allCases, id: \.rawValue) { manipulation in
                        TimeManipulationDetailCard(manipulation: manipulation) {
                            print("=== CARD TAPPED ===")
                            print("Manipulation: \(manipulation.rawValue)")
                            
                            // Ultra simple - just dismiss immediately for testing
                            dismiss()
                        }
                    }
                }
                
                Spacer()
            }
            .padding(20)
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
            .navigationTitle("Time Manipulation")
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
    }
}

struct TimeManipulationDetailCard: View {
    let manipulation: TimeManipulation
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: manipulation.icon)
                    .font(.system(size: 32))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                
                Text(manipulation.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(manipulation.description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Text("\(manipulation.energyCost) Energy")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Button Styles
struct PrimaryQuantumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "#A93DF7") ?? .purple,
                        Color(hex: "#9EE806") ?? .green
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .font(.system(size: 14, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct SecondaryQuantumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .foregroundColor(.white)
            .font(.system(size: 14, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct CompactQuantumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "#A93DF7") ?? .purple,
                        Color(hex: "#9EE806") ?? .green
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .font(.system(size: 12, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct CompactDangerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .background(Color.red.opacity(0.2))
            .foregroundColor(.red)
            .font(.system(size: 12, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.red.opacity(0.5), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}


// MARK: - All Quantum Effects View
struct AllQuantumEffectsView: View {
    let gameViewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedEffect: QuantumEffect?
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(hex: "#190127") ?? .black,
                        Color(hex: "#2A0845") ?? .purple.opacity(0.3)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        ForEach(gameViewModel.gameLogic.availableEffects) { effect in
                            QuantumEffectCard(effect: effect) {
                                selectedEffect = effect
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("All Quantum Effects")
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
        .sheet(item: $selectedEffect) { effect in
            QuantumEffectDetailView(effect: effect, gameViewModel: gameViewModel)
        }
    }
}

#Preview {
    GameDashboard(
        gameViewModel: GameViewModel(
            userSession: UserSession(),
            analytics: AnalyticsService()
        ),
        userSession: UserSession()
    )
}
