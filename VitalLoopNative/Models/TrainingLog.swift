//
//  TrainingLog.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import Foundation
import SwiftData

@Model
final class TrainingLog {
    @Attribute(.unique) var id: String
    var exerciseId: String
    var exerciseName: String
    var sets: Int
    var reps: Int
    var weight: Double? // 可选，因为有些运动不需要重量
    var duration: TimeInterval? // 可选，用于有氧运动
    var date: Date
    var syncedToSupabase: Bool
    var supabaseId: String? // Supabase 中的 ID，用于同步
    
    init(
        id: String = UUID().uuidString,
        exerciseId: String,
        exerciseName: String,
        sets: Int,
        reps: Int,
        weight: Double? = nil,
        duration: TimeInterval? = nil,
        date: Date = Date(),
        syncedToSupabase: Bool = false,
        supabaseId: String? = nil
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.date = date
        self.syncedToSupabase = syncedToSupabase
        self.supabaseId = supabaseId
    }
}

// Supabase 同步用的数据结构
// DTO 必须是线程安全的，不绑定到任何 actor
struct TrainingLogDTO: Codable, Sendable {
    let id: String?
    let exercise_id: String
    let exercise_name: String
    let sets: Int
    let reps: Int
    let weight: Double?
    let duration: TimeInterval?
    let date: Date
    let user_id: String
    
    // 初始化器标记为 nonisolated，因为：
    // 1. 它在 actor 上下文中被调用（SyncManager actor）
    // 2. TrainingLog 对象来自同一个 ModelContext，在 actor 上下文中是安全的
    // 3. 我们只读取值类型属性并复制到 DTO，不修改原始对象
    // DTO 本身是 Sendable，可以在线程间传递
    nonisolated init(from log: TrainingLog, userId: String) {
        // 在 actor 上下文中安全地读取 TrainingLog 属性
        self.id = log.supabaseId
        self.exercise_id = log.exerciseId
        self.exercise_name = log.exerciseName
        self.sets = log.sets
        self.reps = log.reps
        self.weight = log.weight
        self.duration = log.duration
        self.date = log.date
        self.user_id = userId
    }
    
    // 显式实现 Codable，确保编码/解码方法是非隔离的
    enum CodingKeys: String, CodingKey {
        case id
        case exercise_id
        case exercise_name
        case sets
        case reps
        case weight
        case duration
        case date
        case user_id
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id)
        exercise_id = try container.decode(String.self, forKey: .exercise_id)
        exercise_name = try container.decode(String.self, forKey: .exercise_name)
        sets = try container.decode(Int.self, forKey: .sets)
        reps = try container.decode(Int.self, forKey: .reps)
        weight = try container.decodeIfPresent(Double.self, forKey: .weight)
        duration = try container.decodeIfPresent(TimeInterval.self, forKey: .duration)
        date = try container.decode(Date.self, forKey: .date)
        user_id = try container.decode(String.self, forKey: .user_id)
    }
    
    nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encode(exercise_id, forKey: .exercise_id)
        try container.encode(exercise_name, forKey: .exercise_name)
        try container.encode(sets, forKey: .sets)
        try container.encode(reps, forKey: .reps)
        try container.encodeIfPresent(weight, forKey: .weight)
        try container.encodeIfPresent(duration, forKey: .duration)
        try container.encode(date, forKey: .date)
        try container.encode(user_id, forKey: .user_id)
    }
}

