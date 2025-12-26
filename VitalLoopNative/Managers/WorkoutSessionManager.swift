//
//  WorkoutSessionManager.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ Fixed: 补全 SplashView 所需方法，确保 distance 为 Int

import Foundation
import SwiftData
import Observation

@Observable @MainActor
class WorkoutSessionManager {
    var modelContext: ModelContext
    var databaseActor: DatabaseActor
    
    // MARK: - User Session State
    var currentUserId: String?
    
    // MARK: - UI State
    var currentWorkout: Workout?
    var isSessionExpanded: Bool = false
    var startedAt: Date?
    
    // 管理 ActiveExerciseEngine 列表
    var activeExerciseEngines: [ActiveExerciseEngine] = []
    
    var isActive: Bool {
        return currentWorkout != nil
    }
    
    init(modelContext: ModelContext, databaseActor: DatabaseActor) {
        self.modelContext = modelContext
        self.databaseActor = databaseActor
    }
    
    // MARK: - Splash Screen Support (✅ Added)
    
    /// 预加载历史记录
    func prefetchHistory() {
        // 简单实现：打印日志，后续可添加实际预热逻辑
        print("🚀 [SessionManager] History prefetched")
    }
    
    /// 恢复上次未完成的训练
    func restoreActiveSession() {
        guard let userId = currentUserId else { return }
        
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate<Workout> { $0.userId == userId && $0.status == "in_progress" },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        
        if let activeWorkout = try? modelContext.fetch(descriptor).first {
            print("🔄 [SessionManager] Restoring active session: \(activeWorkout.id)")
            self.startSession(workout: activeWorkout)
            self.isSessionExpanded = false // 恢复后默认最小化
        }
    }
    
    // MARK: - Session Control
    
    func startSession(workout: Workout) {
        self.currentWorkout = workout
        self.startedAt = workout.startedAt
        self.isSessionExpanded = true
        self.activeExerciseEngines = []
    }
    
    func startFreeSession() {
        guard let userId = currentUserId else { return }
        Task {
            let workout = await databaseActor.createWorkout(userId: userId, name: "自由训练")
            await MainActor.run {
                self.startSession(workout: workout)
            }
        }
    }
    
    func startTemplateSession(template: WorkoutTemplate) {
        guard let userId = currentUserId else { return }
        Task {
            let workout = await databaseActor.createWorkout(
                userId: userId,
                name: template.name,
                templateId: template.id
            )
            await MainActor.run {
                self.startSession(workout: workout)
            }
        }
    }
    
    func endSession() {
        if let workout = currentWorkout {
            Task {
                await databaseActor.finishWorkout(workout)
            }
        }
        self.currentWorkout = nil
        self.startedAt = nil
        self.isSessionExpanded = false
        self.activeExerciseEngines = []
    }
    
    func expandSession() {
        self.isSessionExpanded = true
    }
    
    func collapseSession() {
        self.isSessionExpanded = false
    }
    
    func minimizeSession() {
        self.isSessionExpanded = false
    }
    
    // MARK: - Exercise Management
    
    func addExercise(exerciseId: String, exerciseName: String) {
        let engine = ActiveExerciseEngine(databaseActor: databaseActor)
        engine.startExercise(exerciseId, name: exerciseName)
        activeExerciseEngines.append(engine)
    }
    
    func removeExercise(id: UUID) {
        activeExerciseEngines.removeAll { $0.id == id }
    }
    
    // MARK: - History & Stats
    
    func fetchLastSessionStats(for exerciseId: String) async -> (weight: Double, reps: Int)? {
        let historyItems = await databaseActor.fetchHistory(for: exerciseId)
        if let lastItem = historyItems.first,
           let w = lastItem.weight,
           let r = lastItem.reps {
            return (w, r)
        }
        return nil
    }
    
    func calculateOneRepMax(for exerciseId: String) async -> Double {
        let historyItems = await databaseActor.fetchHistory(for: exerciseId)
        var max1RM: Double = 0.0
        
        for item in historyItems {
            guard let weight = item.weight, let reps = item.reps, reps > 0 else { continue }
            let estimated1RM = weight * (1.0 + Double(reps) / 30.0)
            if estimated1RM > max1RM {
                max1RM = estimated1RM
            }
        }
        return max1RM
    }
    
    func calculateSessionVolume(workout: Workout) -> Double {
        guard let items = workout.items else { return 0 }
        return items.reduce(0.0) { partialResult, item in
            let w = item.weight ?? 0
            let r = Double(item.reps ?? 0)
            return partialResult + (w * r)
        }
    }
    
    // MARK: - Active Session Helpers
    
    func saveSet(
        workout: Workout,
        exerciseId: String,
        weight: Double?,
        reps: Int?,
        distance: Int?, // ✅ Int
        duration: Int?,
        setTypeId: Int
    ) async {
        _ = await databaseActor.addWorkoutItem(
            workout: workout,
            exerciseId: exerciseId,
            weight: weight,
            reps: reps,
            distance: distance, // ✅ Int
            duration: duration,
            setTypeId: setTypeId,
            restTime: 60
        )
    }
}