//
//  DatabaseActor.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ DatabaseActor (Final)
//  1. 修复 upsertExercise (利用 Model 的默认值)
//  2. 确保 distance 为 Int

import Foundation
import SwiftData

@ModelActor
actor DatabaseActor {
    
    func save<T: PersistentModel>(_ model: T) {
        modelContext.insert(model)
        try? modelContext.save()
    }
    
    func delete<T: PersistentModel>(_ model: T) {
        modelContext.delete(model)
        try? modelContext.save()
    }
    
    func saveChanges() {
        try? modelContext.save()
    }
    
    // MARK: - Workout Operations
    
    func createWorkout(userId: String, name: String, templateId: String? = nil) -> Workout {
        let workout = Workout(
            id: UUID().uuidString,
            userId: userId,
            name: name,
            status: "in_progress",
            startedAt: Date(),
            sourceTemplateId: templateId
        )
        modelContext.insert(workout)
        try? modelContext.save()
        return workout
    }
    
    func finishWorkout(_ workout: Workout) {
        workout.status = "completed"
        workout.completedAt = Date()
        try? modelContext.save()
    }
    
    func addWorkoutItem(
        workout: Workout,
        exerciseId: String,
        weight: Double?,
        reps: Int?,
        distance: Int? = nil, // ✅ Int
        duration: Int? = nil,
        setTypeId: Int? = 1,
        restTime: Int? = 60
    ) -> WorkoutItem {
        let item = WorkoutItem(
            id: UUID().uuidString,
            exerciseId: exerciseId,
            weight: weight,
            reps: reps,
            distance: distance, // ✅ Int
            duration: duration,
            restTime: restTime,
            setTypeId: setTypeId,
            completion: 1,
            createdAt: Date()
        )
        item.workout = workout
        modelContext.insert(item)
        try? modelContext.save()
        return item
    }
    
    func updateWorkoutItem(
        itemId: String,
        weight: Double?,
        reps: Int?,
        distance: Int?, // ✅ Int
        duration: Int?
    ) {
        let predicate = #Predicate<WorkoutItem> { $0.id == itemId }
        let descriptor = FetchDescriptor(predicate: predicate)
        if let item = try? modelContext.fetch(descriptor).first {
            item.weight = weight
            item.reps = reps
            item.distance = distance
            item.duration = duration
            try? modelContext.save()
        }
    }
    
    // MARK: - Exercise Operations
    
    func fetchAllExercises() -> [Exercise] {
        let descriptor = FetchDescriptor<Exercise>(sortBy: [SortDescriptor(\.name)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    /// 插入或更新动作
    func upsertExercise(id: String, name: String) {
        let predicate = #Predicate<Exercise> { $0.id == id }
        let descriptor = FetchDescriptor(predicate: predicate)
        
        if let existing = try? modelContext.fetch(descriptor).first {
            existing.name = name
        } else {
            // ✅ Fix: 因为 Exercise.init 补全了默认参数，这里可以简化调用
            let newExercise = Exercise(id: id, name: name)
            modelContext.insert(newExercise)
        }
        try? modelContext.save()
    }
    
    func seedExercises(_ exercises: [(id: String, name: String)]) {
        for exercise in exercises {
            upsertExercise(id: exercise.id, name: exercise.name)
        }
        try? modelContext.save()
    }
    
    func updateExerciseFavorite(id: String, isFavorite: Bool) {
        let predicate = #Predicate<Exercise> { $0.id == id }
        if let existing = try? modelContext.fetch(FetchDescriptor(predicate: predicate)).first {
            existing.isFavorite = isFavorite
            try? modelContext.save()
        }
    }
    
    // MARK: - History
    
    func fetchHistory(for exerciseId: String) -> [WorkoutItem] {
        let predicate = #Predicate<WorkoutItem> { 
            $0.exerciseId == exerciseId && $0.completion == 1 
        }
        var descriptor = FetchDescriptor(predicate: predicate)
        descriptor.sortBy = [SortDescriptor(\.createdAt, order: .reverse)]
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}