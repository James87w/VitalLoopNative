//
//  MiniWorkoutBar.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  ✅ Fixed: Import Combine & Remove 'return' in Preview

import SwiftUI
import SwiftData
import Combine // ✅ Added import Combine

struct MiniWorkoutBar: View {
    @Environment(WorkoutSessionManager.self) private var sessionManager
    @State private var elapsedTime: TimeInterval = 0
    
    // Timer requires Combine
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        if let workout = sessionManager.currentWorkout {
            VStack(spacing: 0) {
                Divider()
                HStack(spacing: Theme.Spacing.md) {
                    // Status Indicator
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                        .padding(4)
                        .background(Color.green.opacity(0.2))
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(workout.name)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.foreground)
                        
                        Text(formatTime(elapsedTime))
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.mutedForeground)
                    }
                    
                    Spacer()
                    
                    // Expand Button
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            sessionManager.expandSession()
                        }
                    }) {
                        Image(systemName: "chevron.up.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Theme.primary)
                    }
                }
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.cardBackground.opacity(0.95))
                .background(.ultraThinMaterial)
            }
            .onReceive(timer) { _ in
                if let startDate = sessionManager.startedAt {
                    elapsedTime = Date().timeIntervalSince(startDate)
                }
            }
            .onTapGesture {
                withAnimation(.spring) {
                    sessionManager.expandSession()
                }
            }
        }
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) / 60 % 60
        let seconds = Int(timeInterval) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Workout.self, configurations: config)
    let actor = DatabaseActor(modelContainer: container)
    let manager = WorkoutSessionManager(modelContext: container.mainContext, databaseActor: actor)
    let workout = Workout(id: "preview-1", userId: "user-1", name: "Chest Day", startedAt: Date())
    manager.startSession(workout: workout)
    
    VStack {
        Spacer()
        MiniWorkoutBar()
    }
    .environment(manager)
    .modelContainer(container)
}