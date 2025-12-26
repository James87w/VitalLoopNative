//
//  ActiveExerciseEngine.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ ActiveExerciseEngine (Fixed)
//  1. 移除了 TempSet，统一使用 ActiveSet
//  2. 修复了 distance 类型 (ActiveSet Int -> DB Int)，无需转换

import Foundation
import SwiftData
import Combine
import SwiftUI

class ActiveExerciseEngine: ObservableObject, Identifiable {
    let id = UUID()
    
    @Published var currentExerciseId: String?
    @Published var exerciseName: String = ""
    @Published var sets: [ActiveSet] = []
    @Published var isResting: Bool = false
    @Published var restTimeRemaining: Int = 0
    
    private var timer: AnyCancellable?
    private let databaseActor: DatabaseActor
    
    init(databaseActor: DatabaseActor) {
        self.databaseActor = databaseActor
    }
    
    // MARK: - Session Control
    
    func startExercise(_ exerciseId: String, name: String, initialSets: Int = 3) {
        self.currentExerciseId = exerciseId
        self.exerciseName = name
        self.sets = []
        
        for _ in 0..<initialSets {
            sets.append(ActiveSet(
                weight: nil,
                reps: nil,
                distance: nil,
                duration: nil,
                setType: .normal,
                status: .pending
            ))
        }
    }
    
    func addSet(type: SetType = .normal) {
        let lastSet = sets.last
        sets.append(ActiveSet(
            weight: lastSet?.weight,
            reps: lastSet?.reps,
            distance: lastSet?.distance,
            duration: lastSet?.duration,
            setType: type,
            status: .pending
        ))
    }
    
    func removeSet(setId: UUID) {
        sets.removeAll { $0.id == setId }
    }
    
    func updateSet(setId: UUID, updates: (inout ActiveSet) -> Void, shouldSave: Bool = false) {
        if let index = sets.firstIndex(where: { $0.id == setId }) {
            updates(&sets[index])
        }
    }
    
    func cycleSetType(for setId: UUID) {
        if let index = sets.firstIndex(where: { $0.id == setId }) {
            let current = sets[index].setType
            let next: SetType
            switch current {
            case .normal: next = .warmup
            case .warmup: next = .drop
            case .drop: next = .failure
            case .failure: next = .amrap
            case .amrap: next = .normal
            }
            sets[index].setType = next
        }
    }
    
    // MARK: - Completion Logic
    
    func toggleSetCompletion(at index: Int) {
        guard index < sets.count else { return }
        if sets[index].status == .completed {
            sets[index].status = .pending
        } else {
            sets[index].status = .completed
            startRestTimer()
        }
    }
    
    // MARK: - Save Logic
    
    func saveToDatabase(workout: Workout) async {
        guard let exerciseId = currentExerciseId else { return }
        
        for set in sets where set.status == .completed {
            // ✅ distance 已经是 Int，无需转换
            let distanceInt = set.distance
            
            var setTypeId = 2
            switch set.setType {
            case .warmup: setTypeId = 1
            case .normal: setTypeId = 2
            case .drop: setTypeId = 3
            case .failure: setTypeId = 4
            case .amrap: setTypeId = 5
            }
            
            _ = await databaseActor.addWorkoutItem(
                workout: workout,
                exerciseId: exerciseId,
                weight: set.weight,
                reps: set.reps,
                distance: distanceInt, // Int?
                duration: set.duration,
                setTypeId: setTypeId,
                restTime: set.restTime ?? 60
            )
        }
    }
    
    // MARK: - Rest Timer
    
    private func startRestTimer(duration: Int = 60) {
        self.isResting = true
        self.restTimeRemaining = duration
        
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.restTimeRemaining > 0 {
                    self.restTimeRemaining -= 1
                } else {
                    self.isResting = false
                    self.timer?.cancel()
                }
            }
    }
}