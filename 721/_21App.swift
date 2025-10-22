//
//  _21App.swift
//  721
//
//  Created by IGOR on 19/10/2025.
//

import SwiftUI

@main
struct _21App: App {
    @StateObject private var userSession = UserSession()
    @StateObject private var analytics = AnalyticsService()
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var gameViewModel: GameViewModel
    
    init() {
        let userSession = UserSession()
        let analytics = AnalyticsService()
        let gameViewModel = GameViewModel(userSession: userSession, analytics: analytics)
        
        self._userSession = StateObject(wrappedValue: userSession)
        self._analytics = StateObject(wrappedValue: analytics)
        self._gameViewModel = StateObject(wrappedValue: gameViewModel)
        self._taskViewModel = StateObject(wrappedValue: TaskViewModel())
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userSession)
                .environmentObject(analytics)
                .environmentObject(taskViewModel)
                .environmentObject(gameViewModel)
                .onAppear {
                    // Configure task view model with dependencies
                    taskViewModel.configure(analytics: analytics, userSession: userSession)
                }
        }
    }
}
