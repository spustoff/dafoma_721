//
//  QuantumGameView.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import SwiftUI

// MARK: - Game Objects
struct QuantumOrb: Identifiable {
    let id = UUID()
    var position: CGPoint
    let type: OrbType
    var isCollected: Bool = false
    
    enum OrbType: CaseIterable {
        case energy, bonus, danger
        
        var color: Color {
            switch self {
            case .energy: return Color(hex: "#9EE806") ?? .green
            case .bonus: return Color(hex: "#A93DF7") ?? .purple
            case .danger: return .red
            }
        }
        
        var points: Int {
            switch self {
            case .energy: return 10
            case .bonus: return 25
            case .danger: return -15
            }
        }
        
        var icon: String {
            switch self {
            case .energy: return "bolt.fill"
            case .bonus: return "star.fill"
            case .danger: return "xmark.circle.fill"
            }
        }
    }
}

struct Player {
    var position: CGPoint
    var velocity: CGPoint = .zero
    let size: CGFloat = 30
    
    mutating func update() {
        position.x += velocity.x
        position.y += velocity.y
        
        // Apply friction
        velocity.x *= 0.95
        velocity.y *= 0.95
    }
    
    func bounds(in screenSize: CGSize) -> CGRect {
        CGRect(
            x: position.x - size/2,
            y: position.y - size/2,
            width: size,
            height: size
        )
    }
}

// MARK: - Mini Game State
enum MiniGameState {
    case menu, playing, paused, gameOver
}

// MARK: - Quantum Game View
struct QuantumGameView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var userSession: UserSession
    
    @State private var gameState: MiniGameState = .menu
    @State private var player = Player(position: CGPoint(x: 200, y: 400))
    @State private var orbs: [QuantumOrb] = []
    @State private var score: Int = 0
    @State private var timeRemaining: Double = 60.0
    @State private var gameTimer: Timer?
    @State private var orbSpawnTimer: Timer?
    @State private var backgroundParticles: [BackgroundParticle] = []
    @State private var showInstructions = false
    @State private var highScore: Int = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                quantumBackground
                
                // Background particles
                ForEach(backgroundParticles) { particle in
                    Circle()
                        .fill(particle.color.opacity(0.3))
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                }
                
                switch gameState {
                case .menu:
                    menuView(geometry: geometry)
                case .playing:
                    gameView(geometry: geometry)
                case .paused:
                    pausedView(geometry: geometry)
                case .gameOver:
                    gameOverView(geometry: geometry)
                }
            }
        }
        .onAppear {
            loadHighScore()
            generateBackgroundParticles()
            startBackgroundAnimation()
        }
        .onDisappear {
            stopAllTimers()
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Background
    private var quantumBackground: some View {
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
    }
    
    // MARK: - Menu View
    private func menuView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 30) {
            VStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                
                Text("Quantum Collector")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Collect energy orbs, avoid dangers!")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                if highScore > 0 {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(Color(hex: "#FFD700") ?? .yellow)
                        Text("High Score: \(highScore)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                
                Button("Start Game") {
                    startGame()
                }
                .buttonStyle(PrimaryQuantumButtonStyle())
                
                Button("How to Play") {
                    showInstructions = true
                }
                .buttonStyle(SecondaryQuantumButtonStyle())
                
                Button("Back") {
                    dismiss()
                }
                .buttonStyle(SecondaryQuantumButtonStyle())
            }
        }
        .sheet(isPresented: $showInstructions) {
            InstructionsView()
        }
    }
    
    // MARK: - Game View
    private func gameView(geometry: GeometryProxy) -> some View {
        ZStack {
            // Game area
            VStack {
                // HUD
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Score: \(score)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Time: \(Int(timeRemaining))s")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Button("Pause") {
                        pauseGame()
                    }
                    .buttonStyle(SmallQuantumButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)
                
                Spacer()
            }
            
            // Player
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: "#A93DF7") ?? .purple,
                            Color(hex: "#9EE806") ?? .green
                        ],
                        center: .center,
                        startRadius: 5,
                        endRadius: 15
                    )
                )
                .frame(width: player.size, height: player.size)
                .position(player.position)
                .shadow(color: Color(hex: "#A93DF7") ?? .purple, radius: 10)
            
            // Orbs
            ForEach(orbs) { orb in
                if !orb.isCollected {
                    ZStack {
                        Circle()
                            .fill(orb.type.color)
                            .frame(width: 20, height: 20)
                            .shadow(color: orb.type.color, radius: 5)
                        
                        Image(systemName: orb.type.icon)
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                    }
                    .position(orb.position)
                }
            }
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    movePlayer(to: value.location, in: geometry.size)
                }
        )
        .simultaneousGesture(
            TapGesture()
                .onEnded { _ in
                    // For iOS 15.6 compatibility, we'll use a simpler tap handling
                    // Player will move towards center when tapped
                    let centerPoint = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    movePlayer(to: centerPoint, in: geometry.size)
                }
        )
    }
    
    // MARK: - Paused View
    private func pausedView(geometry: GeometryProxy) -> some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Game Paused")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(spacing: 16) {
                    Button("Resume") {
                        resumeGame()
                    }
                    .buttonStyle(PrimaryQuantumButtonStyle())
                    
                    Button("Restart") {
                        startGame()
                    }
                    .buttonStyle(SecondaryQuantumButtonStyle())
                    
                    Button("Quit") {
                        gameState = .menu
                        stopAllTimers()
                    }
                    .buttonStyle(DangerQuantumButtonStyle())
                }
            }
        }
    }
    
    // MARK: - Game Over View
    private func gameOverView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 30) {
            VStack(spacing: 16) {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                
                Text("Game Over!")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Final Score: \(score)")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                
                if score > highScore {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(Color(hex: "#FFD700") ?? .yellow)
                        Text("New High Score!")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#FFD700") ?? .yellow)
                    }
                }
            }
            
            VStack(spacing: 16) {
                Button("Play Again") {
                    startGame()
                }
                .buttonStyle(PrimaryQuantumButtonStyle())
                
                Button("Main Menu") {
                    gameState = .menu
                }
                .buttonStyle(SecondaryQuantumButtonStyle())
            }
        }
    }
    
    // MARK: - Game Logic
    private func startGame() {
        gameState = .playing
        score = 0
        timeRemaining = 60.0
        player.position = CGPoint(x: 200, y: 400)
        player.velocity = .zero
        orbs.removeAll()
        
        // Start timers
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            updateGame()
        }
        
        orbSpawnTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            spawnOrb()
        }
    }
    
    private func pauseGame() {
        gameState = .paused
        gameTimer?.invalidate()
        orbSpawnTimer?.invalidate()
    }
    
    private func resumeGame() {
        gameState = .playing
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            updateGame()
        }
        
        orbSpawnTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            spawnOrb()
        }
    }
    
    private func updateGame() {
        // Update time
        timeRemaining -= 0.016
        if timeRemaining <= 0 {
            endGame()
            return
        }
        
        // Update player
        player.update()
        
        // Keep player in bounds
        let screenBounds = UIScreen.main.bounds
        player.position.x = max(player.size/2, min(screenBounds.width - player.size/2, player.position.x))
        player.position.y = max(100, min(screenBounds.height - 100, player.position.y))
        
        // Check collisions
        checkCollisions()
        
        // Remove collected orbs
        orbs.removeAll { $0.isCollected }
    }
    
    private func spawnOrb() {
        let screenBounds = UIScreen.main.bounds
        let x = CGFloat.random(in: 50...(screenBounds.width - 50))
        let y = CGFloat.random(in: 150...(screenBounds.height - 150))
        
        let orbType: QuantumOrb.OrbType
        let random = Double.random(in: 0...1)
        
        if random < 0.6 {
            orbType = .energy
        } else if random < 0.85 {
            orbType = .bonus
        } else {
            orbType = .danger
        }
        
        let orb = QuantumOrb(position: CGPoint(x: x, y: y), type: orbType)
        orbs.append(orb)
        
        // Limit number of orbs
        if orbs.count > 15 {
            orbs.removeFirst()
        }
    }
    
    private func checkCollisions() {
        let playerBounds = player.bounds(in: UIScreen.main.bounds.size)
        
        for i in orbs.indices {
            if !orbs[i].isCollected {
                let orbBounds = CGRect(
                    x: orbs[i].position.x - 10,
                    y: orbs[i].position.y - 10,
                    width: 20,
                    height: 20
                )
                
                if playerBounds.intersects(orbBounds) {
                    orbs[i].isCollected = true
                    score += orbs[i].type.points
                    
                    // Add quantum points to user session
                    if orbs[i].type.points > 0 {
                        userSession.addQuantumPoints(orbs[i].type.points / 2)
                    }
                }
            }
        }
    }
    
    private func movePlayer(to location: CGPoint, in screenSize: CGSize) {
        let targetPosition = location
        let direction = CGPoint(
            x: targetPosition.x - player.position.x,
            y: targetPosition.y - player.position.y
        )
        
        let distance = sqrt(direction.x * direction.x + direction.y * direction.y)
        if distance > 0 {
            let normalizedDirection = CGPoint(
                x: direction.x / distance,
                y: direction.y / distance
            )
            
            player.velocity = CGPoint(
                x: normalizedDirection.x * 8,
                y: normalizedDirection.y * 8
            )
        }
    }
    
    private func endGame() {
        gameState = .gameOver
        stopAllTimers()
        
        if score > highScore {
            highScore = score
            saveHighScore()
        }
    }
    
    private func stopAllTimers() {
        gameTimer?.invalidate()
        orbSpawnTimer?.invalidate()
    }
    
    // MARK: - Background Animation
    private func generateBackgroundParticles() {
        backgroundParticles = (0..<20).map { _ in
            BackgroundParticle(
                position: CGPoint(
                    x: CGFloat.random(in: 0...400),
                    y: CGFloat.random(in: 0...800)
                ),
                color: [
                    Color(hex: "#A93DF7") ?? .purple,
                    Color(hex: "#9EE806") ?? .green,
                    Color.white
                ].randomElement() ?? .white,
                size: CGFloat.random(in: 2...6)
            )
        }
    }
    
    private func startBackgroundAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            withAnimation(.linear(duration: 0.1)) {
                for i in backgroundParticles.indices {
                    backgroundParticles[i].position.x += CGFloat.random(in: -1...1)
                    backgroundParticles[i].position.y += CGFloat.random(in: -1...1)
                    
                    // Wrap around screen
                    if backgroundParticles[i].position.x < 0 {
                        backgroundParticles[i].position.x = 400
                    } else if backgroundParticles[i].position.x > 400 {
                        backgroundParticles[i].position.x = 0
                    }
                    
                    if backgroundParticles[i].position.y < 0 {
                        backgroundParticles[i].position.y = 800
                    } else if backgroundParticles[i].position.y > 800 {
                        backgroundParticles[i].position.y = 0
                    }
                }
            }
        }
    }
    
    // MARK: - Persistence
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: "quantum_game_high_score")
    }
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "quantum_game_high_score")
    }
}

// MARK: - Background Particle
struct BackgroundParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    let color: Color
    let size: CGFloat
}

// MARK: - Instructions View
struct InstructionsView: View {
    @Environment(\.dismiss) private var dismiss
    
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
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 50))
                                .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                            
                            Text("How to Play")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 20) {
                            InstructionRow(
                                icon: "hand.tap.fill",
                                title: "Movement",
                                description: "Tap or drag to move your quantum collector around the screen"
                            )
                            
                            InstructionRow(
                                icon: "bolt.fill",
                                title: "Energy Orbs",
                                description: "Collect green energy orbs to gain +10 points",
                                color: "#9EE806"
                            )
                            
                            InstructionRow(
                                icon: "star.fill",
                                title: "Bonus Orbs",
                                description: "Collect purple bonus orbs for +25 points",
                                color: "#A93DF7"
                            )
                            
                            InstructionRow(
                                icon: "xmark.circle.fill",
                                title: "Danger Orbs",
                                description: "Avoid red danger orbs or lose -15 points",
                                color: "#FF6B6B"
                            )
                            
                            InstructionRow(
                                icon: "timer",
                                title: "Time Limit",
                                description: "You have 60 seconds to collect as many points as possible"
                            )
                            
                            InstructionRow(
                                icon: "star.circle.fill",
                                title: "Quantum Points",
                                description: "Earn real Quantum Points for your profile while playing!"
                            )
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Instructions")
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

struct InstructionRow: View {
    let icon: String
    let title: String
    let description: String
    let color: String?
    
    init(icon: String, title: String, description: String, color: String? = nil) {
        self.icon = icon
        self.title = title
        self.description = description
        self.color = color
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: color ?? "#A93DF7") ?? .purple)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

// MARK: - Button Styles
struct SmallQuantumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.2))
            .foregroundColor(.white)
            .font(.system(size: 14, weight: .medium))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct DangerQuantumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(Color.red.opacity(0.2))
            .foregroundColor(.red)
            .font(.system(size: 16, weight: .semibold))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.red.opacity(0.5), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    QuantumGameView(userSession: UserSession())
}
