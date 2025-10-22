//
//  ContentView.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var analytics: AnalyticsService
    @EnvironmentObject var taskViewModel: TaskViewModel
    @EnvironmentObject var gameViewModel: GameViewModel
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    @AppStorage("isRequested") var isRequested: Bool = false
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                Text("")
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    Group {
                        if userSession.hasCompletedOnboarding {
                            MainTabView()
                                .environmentObject(userSession)
                                .environmentObject(analytics)
                                .environmentObject(taskViewModel)
                                .environmentObject(gameViewModel)
                        } else {
                            OnboardingView(userSession: userSession)
                        }
                    }
                    .preferredColorScheme(.dark)
                    .onAppear {
                        // Refresh quantum energy when app appears
                        userSession.refreshQuantumEnergy()
                    }
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            check_data()
        }
    }
    
    private func check_data() {
        
        let lastDate = "29.10.2025"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT")
        let targetDate = dateFormatter.date(from: lastDate) ?? Date()
        let now = Date()
        
        guard now > targetDate else {
            
            isBlock = true
            isFetched = true
            
            return
        }
        
        // Дата в прошлом - делаем запрос на сервер
        makeServerRequest()
    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = true
            self.isFetched = true
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                if let httpResponse = response as? HTTPURLResponse {
                    
                    if httpResponse.statusCode == 404 {
                        
                        self.isBlock = true
                        self.isFetched = true
                        
                    } else if httpResponse.statusCode == 200 {
                        
                        self.isBlock = false
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // В случае ошибки сети тоже блокируем
                    self.isBlock = true
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var analytics: AnalyticsService
    @EnvironmentObject var taskViewModel: TaskViewModel
    @EnvironmentObject var gameViewModel: GameViewModel
    
    var body: some View {
        TabView {
            // Game Dashboard
            GameDashboard(gameViewModel: gameViewModel, userSession: userSession)
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("Quantum")
                }
            
            // Task Manager
            TaskManagerView(taskViewModel: taskViewModel, gameViewModel: gameViewModel)
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("Tasks")
                }
            
            // Analytics
            AnalyticsView(analytics: analytics, userSession: userSession)
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Analytics")
                }
            
            // Mini Game
            QuantumGameView(userSession: userSession)
                .tabItem {
                    Image(systemName: "gamecontroller.fill")
                    Text("Game")
                }
            
            // Profile
            ProfileView(userSession: userSession)
                .tabItem {
                    Image(systemName: "person.circle")
                    Text("Profile")
                }
        }
        .accentColor(Color(hex: "#A93DF7") ?? .purple)
        .onAppear {
            // Configure tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color(hex: "#190127") ?? .black)
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

// MARK: - Analytics View
struct AnalyticsView: View {
    @ObservedObject var analytics: AnalyticsService
    @ObservedObject var userSession: UserSession
    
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
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Productivity Level
                        productivityLevelCard
                        
                        // Key Metrics
                        keyMetricsCard
                        
                        // Weekly Progress Chart
                        weeklyProgressCard
                        
                        // Category Distribution
                        categoryDistributionCard
                        
                        // Achievements
                        achievementsCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var productivityLevelCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Productivity Level")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: analytics.currentMetrics.productivityLevel.icon)
                        .font(.system(size: 32))
                        .foregroundColor(Color(hex: analytics.currentMetrics.productivityLevel.color) ?? .white)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(analytics.currentMetrics.productivityLevel.rawValue)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(Int(analytics.currentMetrics.productivityScore * 100))% efficiency")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(hex: analytics.currentMetrics.productivityLevel.color) ?? .white)
                            .frame(
                                width: geometry.size.width * analytics.currentMetrics.productivityScore,
                                height: 8
                            )
                            .animation(.easeInOut(duration: 0.5), value: analytics.currentMetrics.productivityScore)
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
    }
    
    private var keyMetricsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Key Metrics")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                MetricCard(
                    title: "Tasks Today",
                    value: "\(analytics.currentMetrics.tasksCompletedToday)",
                    icon: "checkmark.circle.fill",
                    color: "#9EE806"
                )
                
                MetricCard(
                    title: "Current Streak",
                    value: "\(analytics.currentMetrics.streakDays)",
                    icon: "flame.fill",
                    color: "#A93DF7"
                )
                
                MetricCard(
                    title: "Focus Time",
                    value: formatTime(analytics.currentMetrics.focusTimeToday),
                    icon: "timer",
                    color: "#FFD93D"
                )
                
                MetricCard(
                    title: "Categories",
                    value: "\(analytics.currentMetrics.categoriesWorkedOn.count)",
                    icon: "folder.fill",
                    color: "#FF6B6B"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var weeklyProgressCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Weekly Progress")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(Int(analytics.currentMetrics.weeklyProgress * 100))%")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "#9EE806") ?? .green)
            }
            
            // Simple bar chart
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(analytics.weeklyData) { dataPoint in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: "#A93DF7") ?? .purple)
                            .frame(width: 30, height: max(4, dataPoint.value * 20))
                            .animation(.easeInOut(duration: 0.5), value: dataPoint.value)
                        
                        Text(dataPoint.label)
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .frame(height: 120)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var categoryDistributionCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Category Distribution")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(analytics.categoryData.prefix(5)) { dataPoint in
                    HStack {
                        Text(dataPoint.label)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(Int(dataPoint.value))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
                        
                        // Mini progress bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.white.opacity(0.2))
                                    .frame(height: 4)
                                
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color(hex: "#A93DF7") ?? .purple)
                                    .frame(
                                        width: geometry.size.width * (dataPoint.value / (analytics.categoryData.first?.value ?? 1)),
                                        height: 4
                                    )
                            }
                        }
                        .frame(width: 60, height: 4)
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
    
    private var achievementsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Achievements")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(userSession.achievements.filter { $0.isUnlocked }.prefix(3)) { achievement in
                    HStack(spacing: 12) {
                        Image(systemName: achievement.icon)
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "#FFD700") ?? .yellow)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(achievement.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text(achievement.description)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        Text("+\(achievement.points)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "#9EE806") ?? .green)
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
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct MetricCard: View {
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
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

// MARK: - Profile View
struct ProfileView: View {
    @ObservedObject var userSession: UserSession
    @State private var showingSettings = false
    @State private var showingResetConfirmation = false
    @State private var showingDeleteConfirmation = false
    @State private var showingEditProfile = false
    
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
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Profile header
                        profileHeader
                        
                        // Level progress
                        levelProgressCard
                        
                        // Statistics
                        statisticsCard
                        
                        // Achievements
                        achievementsSection
                        
                        // Settings
                        settingsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Reset Profile", isPresented: $showingResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                userSession.resetProfile()
            }
        } message: {
            Text("This will reset all your progress and settings. You will need to complete onboarding again.")
        }
        .alert("Delete Profile", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                userSession.deleteProfile()
            }
        } message: {
            Text("This will permanently delete all your data. This action cannot be undone.")
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileView(userSession: userSession)
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar and basic info
            VStack(spacing: 12) {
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
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: userSession.currentLevel.icon)
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                
                VStack(spacing: 4) {
                    Text(userSession.username)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(userSession.currentLevel.rawValue)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: userSession.currentLevel.color) ?? .purple)
                }
            }
            
            // Quick stats
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(userSession.totalQuantumPoints)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#9EE806") ?? .green)
                    
                    Text("Quantum Points")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                VStack(spacing: 4) {
                    Text("\(userSession.stats.tasksCompleted)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Tasks Completed")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                VStack(spacing: 4) {
                    Text("\(userSession.stats.currentStreak)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                    
                    Text("Day Streak")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var levelProgressCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Level Progress")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Text("Current Level")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Spacer()
                    
                    Text(userSession.currentLevel.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                // Progress to next level
                if let nextLevel = getNextLevel() {
                    let progress = Double(userSession.totalQuantumPoints - userSession.currentLevel.requiredPoints) / 
                                 Double(nextLevel.requiredPoints - userSession.currentLevel.requiredPoints)
                    
                    VStack(spacing: 8) {
                        HStack {
                            Text("Next: \(nextLevel.rawValue)")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                            
                            Spacer()
                            
                            Text("\(userSession.totalQuantumPoints)/\(nextLevel.requiredPoints)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#9EE806") ?? .green)
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.2))
                                    .frame(height: 8)
                                
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(hex: nextLevel.color) ?? .white)
                                    .frame(
                                        width: geometry.size.width * max(0, min(1, progress)),
                                        height: 8
                                    )
                                    .animation(.easeInOut(duration: 0.5), value: progress)
                            }
                        }
                        .frame(height: 8)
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
    
    private var statisticsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Statistics")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                StatisticItem(
                    title: "Total Time",
                    value: formatTime(userSession.stats.totalTimeSpent),
                    icon: "clock.fill"
                )
                
                StatisticItem(
                    title: "Avg. Duration",
                    value: formatTime(userSession.stats.averageTaskDuration),
                    icon: "timer"
                )
                
                StatisticItem(
                    title: "Longest Streak",
                    value: "\(userSession.stats.longestStreak) days",
                    icon: "flame.fill"
                )
                
                StatisticItem(
                    title: "Total Points",
                    value: "\(userSession.stats.totalPoints)",
                    icon: "star.fill"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var achievementsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Achievements")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(userSession.achievements.filter { $0.isUnlocked }.count)/\(userSession.achievements.count)")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(userSession.achievements.prefix(6)) { achievement in
                    AchievementBadge(achievement: achievement)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var settingsSection: some View {
        VStack(spacing: 16) {
            // Profile management
            VStack(spacing: 12) {
                Button("Edit Profile") {
                    showingEditProfile = true
                }
                .buttonStyle(PrimaryQuantumButtonStyle())
                
                Button("Reset Profile") {
                    showingResetConfirmation = true
                }
                .buttonStyle(DangerButtonStyle())
                
                Button("Delete Profile") {
                    showingDeleteConfirmation = true
                }
                .buttonStyle(DangerButtonStyle())
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
            )
        }
    }
    
    private func getNextLevel() -> UserLevel? {
        let allLevels = UserLevel.allCases
        guard let currentIndex = allLevels.firstIndex(of: userSession.currentLevel),
              currentIndex < allLevels.count - 1 else {
            return nil
        }
        return allLevels[currentIndex + 1]
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct StatisticItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "#A93DF7") ?? .purple)
                .frame(height: 20) // Fixed icon height
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: 20) // Fixed value height
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.center)
                .frame(height: 32) // Fixed title height
        }
        .frame(maxWidth: .infinity, minHeight: 90) // Fixed minimum height
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: achievement.icon)
                .font(.system(size: 20))
                .foregroundColor(achievement.isUnlocked ? Color(hex: "#FFD700") ?? .yellow : .white.opacity(0.3))
                .frame(height: 24) // Fixed icon height
            
            Text(achievement.title)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(achievement.isUnlocked ? .white : .white.opacity(0.3))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(height: 24) // Fixed text height
        }
        .frame(maxWidth: .infinity, minHeight: 70) // Fixed minimum height
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(achievement.isUnlocked ? 0.1 : 0.05))
        )
    }
}



struct DangerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.red.opacity(0.2))
            .foregroundColor(.red)
            .font(.system(size: 16, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.red.opacity(0.5), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @ObservedObject var userSession: UserSession
    @Environment(\.dismiss) private var dismiss
    
    @State private var editedUsername: String = ""
    @State private var editedWorkingHoursStart: Int = 9
    @State private var editedWorkingHoursEnd: Int = 17
    @State private var editedAutoStartTasks: Bool = false
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Username", text: $editedUsername)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Personal Information")
                }
                
                Section {
                    HStack {
                        Text("Working Hours")
                        Spacer()
                        Picker("Start", selection: $editedWorkingHoursStart) {
                            ForEach(6...12, id: \.self) { hour in
                                Text("\(hour):00").tag(hour)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        
                        Text("to")
                        
                        Picker("End", selection: $editedWorkingHoursEnd) {
                            ForEach(13...23, id: \.self) { hour in
                                Text("\(hour):00").tag(hour)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    
                    Toggle("Auto-start tasks", isOn: $editedAutoStartTasks)
                } header: {
                    Text("Preferences")
                } footer: {
                    Text("Set your preferred working hours and task behavior.")
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                        dismiss()
                    }
                    .disabled(editedUsername.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            loadCurrentValues()
        }
    }
    
    private func loadCurrentValues() {
        editedUsername = userSession.username
        editedWorkingHoursStart = userSession.preferences.preferredWorkingHours.lowerBound
        editedWorkingHoursEnd = userSession.preferences.preferredWorkingHours.upperBound
        editedAutoStartTasks = userSession.preferences.autoStartTasks
    }
    
    private func saveProfile() {
        userSession.username = editedUsername.trimmingCharacters(in: .whitespacesAndNewlines)
        userSession.preferences.preferredWorkingHours = editedWorkingHoursStart...editedWorkingHoursEnd
        userSession.preferences.autoStartTasks = editedAutoStartTasks
        
        // Save to UserDefaults
        UserDefaults.standard.set(userSession.username, forKey: "username")
        if let preferencesData = try? JSONEncoder().encode(userSession.preferences) {
            UserDefaults.standard.set(preferencesData, forKey: "userPreferences")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(UserSession())
        .environmentObject(AnalyticsService())
        .environmentObject(TaskViewModel())
        .environmentObject(GameViewModel(userSession: UserSession(), analytics: AnalyticsService()))
}
