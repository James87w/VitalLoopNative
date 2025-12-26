//  WorkoutTemplateModel.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//  Schema: workout_template_items (Flattened: 1 Row = 1 Set)

import Foundation
import SwiftData

/// 训练模板 (Workout Template)
/// 对应表: public.workout_templates
@Model
final class WorkoutTemplate {
    @Attribute(.unique) var id: String
    var userId: String
    var name: String
    var desc: String?          // description
    var isPublic: Bool
    var status: String         // default: 'published'
    
    var createdAt: Date
    var updatedAt: Date
    
    // 关联：包含的所有组 (Sets)
    // 这是一个扁平列表，包含该模板下所有动作的所有组
    @Relationship(deleteRule: .cascade, inverse: \WorkoutTemplateItem.template)
    var items: [WorkoutTemplateItem]? = []
    
    init(
        id: String,
        userId: String,
        name: String,
        desc: String? = nil,
        isPublic: Bool = false,
        status: String = "published",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.desc = desc
        self.isPublic = isPublic
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/// 模板项 (Workout Template Item)
/// 对应表: public.workout_template_items
/// 定义：模板中的单组设置 (Single Set Configuration)
@Model
final class WorkoutTemplateItem {
    @Attribute(.unique) var id: String
    var exerciseId: String
    
    // 排序：0, 1, 2... (全局排序，不分动作)
    var orderIndex: Int
    
    // 目标数值
    var targetReps: Int?
    var targetWeight: Double?
    var targetDistance: Int?
    var targetDuration: Int?
    
    // 配置
    var restTime: Int?         // default: 60
    var setTypeId: Int?        // foreign key -> worktout_set_type (1=Warmup, 2=Normal...)
    var notes: String?
    
    var createdAt: Date
    var updatedAt: Date
    
    // 关联
    var template: WorkoutTemplate?
    
    init(
        id: String,
        exerciseId: String,
        orderIndex: Int,
        targetReps: Int? = nil,
        targetWeight: Double? = nil,
        targetDistance: Int? = nil,
        targetDuration: Int? = nil,
        restTime: Int? = 60,
        setTypeId: Int? = 2,
        notes: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.orderIndex = orderIndex
        self.targetReps = targetReps
        self.targetWeight = targetWeight
        self.targetDistance = targetDistance
        self.targetDuration = targetDuration
        self.restTime = restTime
        self.setTypeId = setTypeId
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}