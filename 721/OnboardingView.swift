//
//  OnboardingView.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import SwiftUI

// MARK: - Onboarding Step
enum OnboardingStep: Int, CaseIterable {
    case welcome = 0
    case introduction = 1
    case features = 2
    case setup = 3
    case ready = 4
    
    var title: String {
        switch self {
        case .welcome:
            return "Welcome to Quantum Task"
        case .introduction:
            return "Bend Time & Space"
        case .features:
            return "Powerful Features"
        case .setup:
            return "Personal Setup"
        case .ready:
            return "Ready to Begin"
        }
    }
    
    var subtitle: String {
        switch self {
        case .welcome:
            return "Where productivity meets quantum mechanics"
        case .introduction:
            return "Master the art of temporal task management"
        case .features:
            return "Discover what makes Quantum Task unique"
        case .setup:
            return "Customize your quantum experience"
        case .ready:
            return "Your quantum journey starts now"
        }
    }
    
    var icon: String {
        switch self {
        case .welcome:
            return "sparkles"
        case .introduction:
            return "infinity"
        case .features:
            return "star.circle.fill"
        case .setup:
            return "person.circle.fill"
        case .ready:
            return "rocket.fill"
        }
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @ObservedObject var userSession: UserSession
    @State private var currentStep: OnboardingStep = .welcome
    @State private var username: String = ""
    @State private var animateParticles: Bool = false
    @State private var showWelcomeAnimation: Bool = false
    
    private let quantumColors = ["#190127", "#A93DF7", "#9EE806"]
    
    var body: some View {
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
            
            // Quantum particles background
            if animateParticles {
                QuantumParticlesView()
                    .ignoresSafeArea()
            }
            
            VStack(spacing: 0) {
                // Progress indicator
                OnboardingProgressView(currentStep: currentStep)
                    .padding(.top, 20)
                
                Spacer()
                
                // Main content
                TabView(selection: $currentStep) {
                    ForEach(OnboardingStep.allCases, id: \.rawValue) { step in
                        onboardingStepView(for: step)
                            .tag(step)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.5), value: currentStep)
                
                Spacer()
                
                // Navigation buttons
                OnboardingNavigationView(
                    currentStep: $currentStep,
                    username: $username,
                    userSession: userSession
                )
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - Step Views
    @ViewBuilder
    private func onboardingStepView(for step: OnboardingStep) -> some View {
        VStack(spacing: 30) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#A93DF7") ?? .purple,
                                Color(hex: "#9EE806") ?? .green
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(showWelcomeAnimation ? 1.0 : 0.8)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: showWelcomeAnimation)
                
                Image(systemName: step.icon)
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(.white)
                    .scaleEffect(showWelcomeAnimation ? 1.0 : 0.5)
                    .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(0.2), value: showWelcomeAnimation)
            }
            
            // Title and subtitle
            VStack(spacing: 12) {
                Text(step.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(showWelcomeAnimation ? 1.0 : 0.0)
                    .offset(y: showWelcomeAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.4), value: showWelcomeAnimation)
                
                Text(step.subtitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .opacity(showWelcomeAnimation ? 1.0 : 0.0)
                    .offset(y: showWelcomeAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.6), value: showWelcomeAnimation)
            }
            
            // Step-specific content
            stepSpecificContent(for: step)
                .opacity(showWelcomeAnimation ? 1.0 : 0.0)
                .offset(y: showWelcomeAnimation ? 0 : 30)
                .animation(.easeOut(duration: 0.8).delay(0.8), value: showWelcomeAnimation)
        }
        .padding(.horizontal, 40)
        .onAppear {
            withAnimation {
                showWelcomeAnimation = true
            }
        }
    }
    
    @ViewBuilder
    private func stepSpecificContent(for step: OnboardingStep) -> some View {
        switch step {
        case .welcome:
            VStack(spacing: 20) {
                Text("Transform your productivity with quantum-powered task management")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 20) {
                    FeatureBadge(icon: "clock.arrow.circlepath", text: "Time Bending")
                    FeatureBadge(icon: "star.fill", text: "Quantum Points")
                    FeatureBadge(icon: "chart.line.uptrend.xyaxis", text: "Analytics")
                }
            }
            
        case .introduction:
            VStack(spacing: 25) {
                Text("Experience a new dimension of productivity where tasks become quantum events and time bends to your will.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 15) {
                    QuantumFeatureRow(icon: "waveform.path", title: "Quantum Field", description: "Your productivity creates ripples in spacetime")
                    QuantumFeatureRow(icon: "bolt.fill", title: "Temporal Energy", description: "Harness quantum energy to boost performance")
                    QuantumFeatureRow(icon: "infinity", title: "Time Manipulation", description: "Slow, speed up, or freeze time itself")
                }
            }
            
        case .features:
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 20) {
                FeatureCard(icon: "list.bullet.rectangle", title: "Smart Tasks", description: "AI-powered task management")
                FeatureCard(icon: "gamecontroller.fill", title: "Gamification", description: "Level up your productivity")
                FeatureCard(icon: "chart.bar.fill", title: "Analytics", description: "Deep insights into your habits")
                FeatureCard(icon: "sparkles", title: "Quantum Effects", description: "Visual feedback that motivates")
            }
            
        case .setup:
            VStack(spacing: 25) {
                VStack(spacing: 15) {
                    Text("What should we call you?")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    TextField("Enter your name", text: $username)
                        .textFieldStyle(QuantumTextFieldStyle())
                        .submitLabel(.done)
                }
                
                VStack(spacing: 20) {
                    Text("Ready to Begin!")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Your quantum productivity journey is about to start. You can customize your experience later in the Profile section.")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
            }
            
        case .ready:
            VStack(spacing: 25) {
                Text("You're all set to begin your quantum productivity journey!")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 15) {
                    ReadyFeature(icon: "target", title: "Set Your Goals", description: "Define what you want to achieve")
                    ReadyFeature(icon: "play.circle.fill", title: "Start Your First Task", description: "Begin bending time to your will")
                    ReadyFeature(icon: "chart.line.uptrend.xyaxis", title: "Track Progress", description: "Watch your quantum field grow stronger")
                }
                
                Text("Remember: The quantum field responds to consistency and focus.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)
            }
        }
    }
    
    // MARK: - Helper Methods
    private func startAnimations() {
        withAnimation(.easeInOut(duration: 1.0)) {
            animateParticles = true
        }
    }
}

// MARK: - Supporting Views
struct OnboardingProgressView: View {
    let currentStep: OnboardingStep
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(OnboardingStep.allCases, id: \.rawValue) { step in
                Circle()
                    .fill(step.rawValue <= currentStep.rawValue ? 
                          Color(hex: "#A93DF7") ?? .purple : 
                          Color.white.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .scaleEffect(step == currentStep ? 1.2 : 1.0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: currentStep)
            }
        }
    }
}

struct OnboardingNavigationView: View {
    @Binding var currentStep: OnboardingStep
    @Binding var username: String
    let userSession: UserSession
    
    var body: some View {
        HStack {
            if currentStep != .welcome {
                Button("Back") {
                    withAnimation {
                        if let previousStep = OnboardingStep(rawValue: currentStep.rawValue - 1) {
                            currentStep = previousStep
                        }
                    }
                }
                .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            Button(currentStep == .ready ? "Get Started" : "Next") {
                if currentStep == .ready {
                    completeOnboarding()
                } else {
                    withAnimation {
                        if let nextStep = OnboardingStep(rawValue: currentStep.rawValue + 1) {
                            currentStep = nextStep
                        }
                    }
                }
            }
            .buttonStyle(QuantumButtonStyle())
            .disabled(currentStep == .setup && username.isEmpty)
        }
        .padding(.horizontal, 40)
    }
    
    private func completeOnboarding() {
        let finalUsername = username.isEmpty ? "Quantum Explorer" : username
        userSession.completeOnboarding(username: finalUsername)
    }
}

struct FeatureBadge: View {
    let icon: String
    let text: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "#9EE806") ?? .green)
            
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(width: 80)
    }
}

struct QuantumFeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
    }
}

struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
            
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            
            Text(description)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}


struct ReadyFeature: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color(hex: "#A93DF7") ?? .purple)
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
    }
}

struct QuantumParticlesView: View {
    @State private var particles: [AnimatedParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
            }
        }
        .onAppear {
            generateParticles()
            startParticleAnimation()
        }
    }
    
    private func generateParticles() {
        particles = (0..<20).map { _ in
            AnimatedParticle(
                position: CGPoint(
                    x: CGFloat.random(in: 0...400),
                    y: CGFloat.random(in: 0...800)
                ),
                color: [
                    Color(hex: "#A93DF7") ?? .purple,
                    Color(hex: "#9EE806") ?? .green,
                    Color.white
                ].randomElement() ?? .white,
                size: CGFloat.random(in: 2...6),
                opacity: Double.random(in: 0.3...0.8)
            )
        }
    }
    
    private func startParticleAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            withAnimation(.linear(duration: 0.1)) {
                for i in particles.indices {
                    particles[i].position.x += CGFloat.random(in: -1...1)
                    particles[i].position.y += CGFloat.random(in: -1...1)
                    particles[i].opacity = Double.random(in: 0.2...0.8)
                }
            }
        }
    }
}

struct AnimatedParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
    let color: Color
    let size: CGFloat
    var opacity: Double
}

// MARK: - Custom Styles
struct QuantumTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#A93DF7") ?? .purple, lineWidth: 1)
                    )
            )
            .foregroundColor(.white)
            .font(.system(size: 16))
    }
}

struct QuantumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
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
            .font(.system(size: 16, weight: .semibold))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Color Extension
extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    OnboardingView(userSession: UserSession())
}
