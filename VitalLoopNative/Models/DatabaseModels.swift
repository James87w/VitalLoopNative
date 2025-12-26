//
//  DatabaseModels.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import Foundation

// MARK: - Exercise Category Database Model
/// 对应数据库表: exercise_categories
struct ExerciseCategoryDTO: Codable, Sendable {
    let id: Int
    let name: String
    let description: String?
    let deletedAt: Date?
    let defaultTrackerMode: String
    let nameZh: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case deletedAt = "deleted_at"
        case defaultTrackerMode = "default_tracker_mode"
        case nameZh = "name_zh"
    }
    
    /// 获取显示名称（优先使用中文名称，否则使用英文名称）
    var effectiveName: String {
        return nameZh ?? name
    }
    
    /// 获取 emoji（基于类别类型）
    var effectiveEmoji: String {
        // 根据 default_tracker_mode 或 name 返回对应的 emoji
        switch defaultTrackerMode.lowercased() {
        case "strength":
            return "💪"
        case "cardio":
            return "🏃"
        case "flexibility":
            return "🧘"
        default:
            // 根据名称推断
            let lowerName = name.lowercased()
            if lowerName.contains("strength") || lowerName.contains("力量") {
                return "💪"
            } else if lowerName.contains("cardio") || lowerName.contains("有氧") {
                return "🏃"
            } else if lowerName.contains("flexibility") || lowerName.contains("柔韧") {
                return "🧘"
            } else if lowerName.contains("plyometric") || lowerName.contains("爆发") {
                return "⚡"
            }
            return "🏋️"
        }
    }
}

// MARK: - Muscle Group Database Model
/// 对应数据库表: muscle_groups
struct MuscleGroupDTO: Codable, Sendable {
    let id: Int
    let name: String
    let deletedAt: Date?
    let regionId: Int?
    let nameZh: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case deletedAt = "deleted_at"
        case regionId = "region_id"
        case nameZh = "name_zh"
    }
    
    /// 获取显示名称（优先使用中文名称，否则使用英文名称）
    var effectiveName: String {
        return nameZh ?? name
    }
}

