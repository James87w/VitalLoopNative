//
//  Exercise.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//
//  ✅ Fixed: 为 init 添加默认参数值，修复 DatabaseActor 调用报错

import Foundation
import SwiftData

@Model
final class Exercise {
    @Attribute(.unique) var id: String
    var name: String
    var categoryId: Int
    var weightMechanic: String
    var targetMuscleIds: [Int]
    var equipmentIds: [Int]
    var isFavorite: Bool = false
    var lastViewedAt: Date?
    
    var videoUrl: String?
    var exerciseDescription: String?
    var instructions: String?
    
    // ✅ 修复：为所有非可选参数提供默认值
    init(
        id: String,
        name: String,
        categoryId: Int = 0,                  // Default: 0
        weightMechanic: String = "isolation", // Default: isolation
        targetMuscleIds: [Int] = [],          // Default: empty
        equipmentIds: [Int] = [],             // Default: empty
        isFavorite: Bool = false,
        lastViewedAt: Date? = nil,
        videoUrl: String? = nil,
        exerciseDescription: String? = nil,
        instructions: String? = nil
    ) {
        self.id = id
        self.name = name
        self.categoryId = categoryId
        self.weightMechanic = weightMechanic
        self.targetMuscleIds = targetMuscleIds
        self.equipmentIds = equipmentIds
        self.isFavorite = isFavorite
        self.lastViewedAt = lastViewedAt
        self.videoUrl = videoUrl
        self.exerciseDescription = exerciseDescription
        self.instructions = instructions
    }
}

// JSON 解码结构 (保持不变)
struct ExerciseJSON: Codable, Sendable {
    let id: String
    let name: String
    let category_id: Int
    let weight_mechanic: String
    let target_muscle_ids: [Int]
    let equipment_ids: [Int]
    
    nonisolated func toExercise() -> Exercise {
        Exercise(
            id: id,
            name: name,
            categoryId: category_id,
            weightMechanic: weight_mechanic,
            targetMuscleIds: target_muscle_ids,
            equipmentIds: equipment_ids,
            isFavorite: false
        )
    }
}