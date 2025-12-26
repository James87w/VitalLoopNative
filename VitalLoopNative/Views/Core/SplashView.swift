//
//  SplashView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-24.
//
//  ✅ SplashView (Fixed)
//  1. 移除了对 modelContext 的 nil 检查 (它现在是非可选的)
//  2. 正确调用 sessionManager 的新方法

import SwiftUI
import SwiftData

struct SplashView: View {
    @Bindable var appState: AppState
    var sessionManager: WorkoutSessionManager
    var authViewModel: AuthViewModel
    
    @State private var isAnimating = false
    @State private var loadingText = "Loading..."
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 80))
                    .foregroundStyle(Theme.primary)
                    .scaleEffect(isAnimating ? 1.0 : 0.8)
                    .opacity(isAnimating ? 1.0 : 0.0)
                
                Text("VitalLoop")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                    .opacity(isAnimating ? 1.0 : 0.0)
                
                Text(loadingText)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.mutedForeground)
                    .padding(.top, 20)
                    .opacity(0.8)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                isAnimating = true
            }
            Task {
                await performStartupTasks()
            }
        }
    }
    
    @MainActor
    private func performStartupTasks() async {
        loadingText = "Checking account..."
        await authViewModel.checkAuthStatus()
        
        if let userId = authViewModel.currentUserId {
            sessionManager.currentUserId = userId
        }
        
        loadingText = "Syncing data..."
        // Sync logic here if needed
        
        loadingText = "Warming up engines..."
        
        // ✅ 修复: modelContext 是非可选的，直接调用
        sessionManager.prefetchHistory()
        sessionManager.restoreActiveSession()
        
        try? await Task.sleep(nanoseconds: 2000_000_000) // 2秒延迟
        
        withAnimation(.easeInOut(duration: 1.2)) {
            appState.finishLaunch()
        }
    }
}