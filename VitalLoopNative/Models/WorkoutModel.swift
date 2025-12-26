//  WorkoutModel.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//  ✅ Fixed: distance 类型改为 Int?

import Foundation
import SwiftData

@Model 
final class Workout {
    @Attribute(.unique) var id: String 
    var userId: String 
    var name: String
    var status: String 
    var startedAt: Date 
    var completedAt: Date? 
    var createdAt: Date
    var sourceTemplateId: String?
    
    @Relationship(deleteRule: .cascade, inverse: \WorkoutItem.workout)
    var items: [WorkoutItem]? = []
    
    init(
        id: String,
        userId: String,
        name: String = "New Workout",
        status: String = "in_progress",
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        createdAt: Date = Date(),
        sourceTemplateId: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.status = status
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.createdAt = createdAt
        self.sourceTemplateId = sourceTemplateId
    }
}

@Model
final class WorkoutItem {
    @Attribute(.unique) var id: String
    var exerciseId: String
    var createdAt: Date

    var weight: Double?
    var reps: Int?
    var distance: Int?      // ✅ Int (meters)
    var duration: Int?

    var restTime: Int?
    var setTypeId: Int?
    var completion: Int
    
    var workout: Workout?
    
    init(
        id: String,
        exerciseId: String,
        weight: Double? = nil,
        reps: Int? = nil,
        distance: Int? = nil, // ✅ Int
        duration: Int? = nil,
        restTime: Int? = nil,
        setTypeId: Int? = 2,
        completion: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.weight = weight
        self.reps = reps
        self.distance = distance
        self.duration = duration
        self.restTime = restTime
        self.setTypeId = setTypeId
        self.completion = completion
        self.createdAt = createdAt
    }

    var isCompleted: Bool {
        return completion == 1
    }
}

@Model 
final class WorkoutSetType {
    @Attribute(.unique) var id: Int
    var name: String
    var nameZh: String?
    
    init(id: Int, name: String, nameZh: String? = nil) {
        self.id = id
        self.name = name
        self.nameZh = nameZh
    }
}