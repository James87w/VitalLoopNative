//
//  ExerciseCategory.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import Foundation
import Observation

/// 运动类别管理器 - 从 Supabase 数据库加载真实数据
@Observable
@MainActor
final class ExerciseCategoryManager {
    static let shared = ExerciseCategoryManager()
    
    private(set) var categories: [ExerciseCategory] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    
    private var categoryMap: [Int: ExerciseCategory] = [:]
    
    private init() {
        // 初始化时使用默认值，稍后从数据库加载
        loadDefaultCategories()
    }
    
    /// 从 Supabase 数据库加载类别数据
    func loadFromDatabase() async {
        // 如果已经加载过数据，跳过重复请求
        guard categories.isEmpty else {
            print("✅ Categories already loaded, skipping network request")
            return
        }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let loader = DatabaseDataLoader()
            let categoryDTOs = try await loader.loadExerciseCategories()
            
            // 转换为 ExerciseCategory 数组
            var newCategories: [ExerciseCategory] = []
            var newMap: [Int: ExerciseCategory] = [:]
            
            for dto in categoryDTOs {
                let category = ExerciseCategory(
                    id: dto.id,
                    name: dto.effectiveName,  // 使用 effectiveName（支持 display_name）
                    emoji: dto.effectiveEmoji  // 使用 effectiveEmoji（支持 icon 后备）
                )
                newCategories.append(category)
                newMap[dto.id] = category
            }
            
            // 按 ID 排序
            newCategories.sort { $0.id < $1.id }
            
            self.categories = newCategories
            self.categoryMap = newMap
            
            print("✅ Loaded \(categories.count) categories from database")
        } catch {
            self.errorMessage = error.localizedDescription
            print("❌ Failed to load categories: \(error)")
            // 如果加载失败，继续使用默认值
        }
    }
    
    /// 根据 ID 获取类别
    func category(for id: Int) -> ExerciseCategory? {
        return categoryMap[id]
    }
    
    /// 获取所有类别
    var allCategories: [ExerciseCategory] {
        return categories
    }
    
    /// 加载默认类别（作为后备）
    private func loadDefaultCategories() {
        let defaultCategories: [ExerciseCategory] = [
            ExerciseCategory(id: 1, name: "力量训练", emoji: "💪"),
            ExerciseCategory(id: 2, name: "有氧运动", emoji: "🏃"),
            ExerciseCategory(id: 3, name: "柔韧性", emoji: "🧘"),
            ExerciseCategory(id: 4, name: "爆发力", emoji: "⚡")
        ]
        
        self.categories = defaultCategories
        self.categoryMap = Dictionary(uniqueKeysWithValues: defaultCategories.map { ($0.id, $0) })
    }
}

/// 运动类别结构体 - 从数据库数据创建
struct ExerciseCategory: Identifiable, Hashable {
    let id: Int
    let name: String
    let emoji: String
    
    var displayName: String { name }
    
    init(id: Int, name: String, emoji: String) {
        self.id = id
        self.name = name
        self.emoji = emoji
    }
}

/// 目标肌肉管理器 - 从 Supabase 数据库加载真实数据
@Observable
@MainActor
final class TargetMuscleManager {
    static let shared = TargetMuscleManager()
    
    private(set) var muscles: [Muscle] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    
    private var muscleMap: [Int: Muscle] = [:]
    
    private init() {
        // 初始化时使用默认值，稍后从数据库加载
        loadDefaultMuscles()
    }
    
    /// 从 Supabase 数据库加载肌肉数据
    func loadFromDatabase() async {
        // 如果已经加载过数据，跳过重复请求
        guard muscles.isEmpty else {
            print("✅ Muscles already loaded, skipping network request")
            return
        }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let loader = DatabaseDataLoader()
            let muscleGroupDTOs = try await loader.loadMuscleGroups()
            
            // 转换为 Muscle 数组
            var newMuscles: [Muscle] = []
            var newMap: [Int: Muscle] = [:]
            
            for dto in muscleGroupDTOs {
                let muscle = Muscle(id: dto.id, name: dto.effectiveName)  // 使用 effectiveName（支持 name_zh）
                newMuscles.append(muscle)
                newMap[dto.id] = muscle
            }
            
            // 按 ID 排序
            newMuscles.sort { $0.id < $1.id }
            
            self.muscles = newMuscles
            self.muscleMap = newMap
            
            print("✅ Loaded \(muscles.count) muscle groups from database")
        } catch {
            self.errorMessage = error.localizedDescription
            print("❌ Failed to load muscles: \(error)")
            // 如果加载失败，继续使用默认值
        }
    }
    
    /// 根据 ID 获取肌肉名称
    func name(for id: Int) -> String {
        return muscleMap[id]?.name ?? "未知肌肉"
    }
    
    /// 根据 ID 获取肌肉对象
    func muscle(for id: Int) -> Muscle? {
        return muscleMap[id]
    }
    
    /// 获取所有肌肉
    var allMuscles: [Muscle] {
        return muscles
    }
    
    /// 加载默认肌肉（作为后备）
    private func loadDefaultMuscles() {
        let defaultMuscles: [Muscle] = [
            Muscle(id: 1, name: "二头肌"),
            Muscle(id: 2, name: "三头肌"),
            Muscle(id: 3, name: "前臂"),
            Muscle(id: 4, name: "肩膀"),
            Muscle(id: 5, name: "胸部"),
            Muscle(id: 6, name: "腹部"),
            Muscle(id: 7, name: "小腿"),
            Muscle(id: 8, name: "臀部"),
            Muscle(id: 9, name: "上背"),
            Muscle(id: 10, name: "大腿"),
            Muscle(id: 11, name: "核心"),
            Muscle(id: 12, name: "背部"),
            Muscle(id: 13, name: "前臂"),
            Muscle(id: 14, name: "侧腹"),
            Muscle(id: 15, name: "股四头肌"),
            Muscle(id: 16, name: "手腕")
        ]
        
        self.muscles = defaultMuscles
        self.muscleMap = Dictionary(uniqueKeysWithValues: defaultMuscles.map { ($0.id, $0) })
    }
}

/// 肌肉结构体 - 从数据库数据创建
struct Muscle: Identifiable, Hashable {
    let id: Int
    let name: String
    
    init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}

/// 向后兼容的 TargetMuscle 结构体
struct TargetMuscle {
    static func name(for id: Int) -> String {
        return TargetMuscleManager.shared.name(for: id)
    }
}

