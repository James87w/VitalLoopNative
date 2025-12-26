//
//  DatabaseDataLoader.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import Foundation
import Supabase

/// 从 Supabase 数据库加载类别和肌肉组数据的加载器
@MainActor
final class DatabaseDataLoader {
    private let supabase: SupabaseClient?
    
    init() {
        self.supabase = SupabaseManager.shared.client
    }
    
    /// 从数据库加载所有运动类别
    /// 表名: exercise_categories
    func loadExerciseCategories() async throws -> [ExerciseCategoryDTO] {
        guard let supabase = supabase else {
            // 优雅处理：如果 Supabase 未配置，返回空数组而不是抛出错误
            print("⚠️ Supabase not configured. Skipping category load.")
            return []
        }
        
        // 加载所有类别（包括已删除的，在应用层过滤）
        let allCategories: [ExerciseCategoryDTO] = try await supabase
            .from("exercise_categories")
            .select("id, name, description, deleted_at, default_tracker_mode, name_zh")
            .order("id")
            .execute()
            .value
        
        // 过滤已删除的记录
        let categories = allCategories.filter { $0.deletedAt == nil }
        
        print("✅ Loaded \(categories.count) categories from table 'exercise_categories'")
        return categories
    }
    
    // 缓存已加载的类别，避免重复请求
    private static var cachedCategories: [ExerciseCategoryDTO]?
    
    /// 从数据库加载所有肌肉组
    /// 表名: muscle_groups
    func loadMuscleGroups() async throws -> [MuscleGroupDTO] {
        guard let supabase = supabase else {
            // 优雅处理：如果 Supabase 未配置，返回空数组而不是抛出错误
            print("⚠️ Supabase not configured. Skipping muscle group load.")
            return []
        }
        
        // 加载所有肌肉组（包括已删除的，在应用层过滤）
        let allMuscleGroups: [MuscleGroupDTO] = try await supabase
            .from("muscle_groups")
            .select("id, name, deleted_at, region_id, name_zh")
            .order("id")
            .execute()
            .value
        
        // 过滤已删除的记录
        let muscleGroups = allMuscleGroups.filter { $0.deletedAt == nil }
        
        print("✅ Loaded \(muscleGroups.count) muscle groups from table 'muscle_groups'")
        return muscleGroups
    }
    
    // 缓存已加载的肌肉组，避免重复请求
    private static var cachedMuscleGroups: [MuscleGroupDTO]?
    
    /// 同时加载类别和肌肉组数据
    func loadAll() async throws -> (categories: [ExerciseCategoryDTO], muscleGroups: [MuscleGroupDTO]) {
        async let categories = loadExerciseCategories()
        async let muscleGroups = loadMuscleGroups()
        
        return try await (categories: categories, muscleGroups: muscleGroups)
    }
}

enum DatabaseLoadError: LocalizedError {
    case supabaseNotConfigured
    case tableNotFound(String)
    
    var errorDescription: String? {
        switch self {
        case .supabaseNotConfigured:
            return "Supabase 未配置。请检查 SupabaseManager 配置。"
        case .tableNotFound(let tableName):
            return "表 '\(tableName)' 未找到。请检查数据库结构。"
        }
    }
}
