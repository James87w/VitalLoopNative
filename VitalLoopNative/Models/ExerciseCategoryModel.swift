//
//  ExerciseCategoryModel.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Schema Verified: exercise_categories table from direct database query
//  Columns: id (integer), name (text), description (text), deleted_at (timestamp), 
//           default_tracker_mode (text), name_zh (text)

import Foundation
import SwiftData

/// Exercise Category Model - 运动类别模型（SwiftData）
/// Schema Reference: exercise_categories table (verified via direct DB query)
/// Note: This is separate from the ExerciseCategory struct used by ExerciseCategoryManager
@Model
final class ExerciseCategoryModel {
    @Attribute(.unique) var id: Int // Schema: id (integer, PRIMARY KEY)
    var name: String // Schema: name (text NOT NULL UNIQUE)
    var nameZh: String? // Schema: name_zh (text, optional)
    var categoryDescription: String? // Schema: description (text, optional) - renamed to avoid Swift reserved keyword
    var defaultTrackerMode: String? // Schema: default_tracker_mode (text, optional)
    var deletedAt: Date? // Schema: deleted_at (timestamp with time zone, nullable)
    
    init(
        id: Int,
        name: String,
        nameZh: String? = nil,
        categoryDescription: String? = nil,
        defaultTrackerMode: String? = nil,
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.nameZh = nameZh
        self.categoryDescription = categoryDescription
        self.defaultTrackerMode = defaultTrackerMode
        self.deletedAt = deletedAt
    }
    
    /// 获取显示名称（优先使用中文名称）
    var displayName: String {
        return nameZh ?? name
    }
    
    /// 获取 emoji（基于类别类型）
    var emoji: String {
        // 根据 default_tracker_mode 或 name 返回对应的 emoji
        if let mode = defaultTrackerMode?.lowercased() {
            switch mode {
            case "strength": return "💪"
            case "cardio": return "🏃"
            case "flexibility": return "🧘"
            default: break
            }
        }
        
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

