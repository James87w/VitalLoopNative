//
//  FastMetadataLoader.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Fast Metadata Loader - 非阻塞并行获取
//  ✅ 使用独立的 ModelContext 和 Task.detached，绕过 DatabaseActor 的串行瓶颈
//  这确保了即使同步操作正在占用 DatabaseActor，UI 也能立即获取过滤器元数据

import Foundation
import SwiftData

/// 快速元数据加载器
/// ✅ 使用独立的 ModelContext 和后台任务，完全绕过 DatabaseActor
/// 这允许 UI 在同步操作进行时并行读取数据，不受 Actor 串行队列的影响
struct FastMetadataLoader {
    
    /// 加载过滤器元数据（非阻塞）
    /// - Parameter container: SwiftData ModelContainer
    /// - Returns: 元组包含肌肉组、设备、身体区域和类别的 FilterOptionItem 数组
    /// 
    /// ✅ 关键特性：
    /// 1. 使用 `Task.detached` 在独立线程执行，不阻塞主线程或 DatabaseActor
    /// 2. 创建全新的 `ModelContext`，与 DatabaseActor 的上下文完全隔离
    /// 3. SQLite WAL 模式支持并发读取，即使同步操作正在写入
    /// 4. 优先级设置为 `.userInitiated`，确保快速响应
    static func load(container: ModelContainer) async -> (
        muscles: [FilterOptionItem],
        equipment: [FilterOptionItem],
        bodyRegions: [FilterOptionItem],
        categories: [FilterOptionItem]
    ) {
        let startTime = Date()
        print("⚡ [FastMetadataLoader] Starting parallel fetch (bypassing DatabaseActor)...")
        
        // ✅ 在独立任务中执行，完全绕过 DatabaseActor 的串行队列
        return await Task.detached(priority: .userInitiated) {
            // ✅ 创建全新的、独立的 ModelContext
            // 这个上下文与 DatabaseActor 的上下文完全隔离，可以并行读取
            let context = ModelContext(container)
            
            do {
                // 获取所有肌肉组
                let muscleDescriptor = FetchDescriptor<MuscleGroup>(
                    sortBy: [SortDescriptor(\.name)]
                )
                let muscleGroups = try context.fetch(muscleDescriptor)
                let muscleOptions = muscleGroups
                    .filter { $0.deletedAt == nil } // 只包含未删除的
                    .map { FilterOptionItem(id: $0.id, name: $0.displayName) }
                
                // 获取所有设备
                let equipmentDescriptor = FetchDescriptor<Equipment>(
                    sortBy: [SortDescriptor(\.name)]
                )
                let equipmentList = try context.fetch(equipmentDescriptor)
                let equipmentOptions = equipmentList
                    .map { FilterOptionItem(id: $0.id, name: $0.name) }
                
                // 获取所有身体区域
                let bodyRegionDescriptor = FetchDescriptor<BodyRegion>(
                    sortBy: [SortDescriptor(\.name)]
                )
                let bodyRegionsList = try context.fetch(bodyRegionDescriptor)
                let bodyRegionOptions = bodyRegionsList
                    .map { FilterOptionItem(id: $0.id, name: $0.name) }
                
                // 获取所有类别
                let categoryDescriptor = FetchDescriptor<ExerciseCategoryModel>(
                    sortBy: [SortDescriptor(\.name)]
                )
                let categoriesList = try context.fetch(categoryDescriptor)
                let categoryOptions = categoriesList
                    .filter { $0.deletedAt == nil } // 只包含未删除的
                    .map { FilterOptionItem(id: $0.id, name: $0.displayName) }
                
                let totalTime = Date().timeIntervalSince(startTime) * 1000
                print("⚡ [FastMetadataLoader] ✅ Parallel fetch completed in \(String(format: "%.2f", totalTime))ms")
                print("⚡ [FastMetadataLoader] Summary: muscles=\(muscleOptions.count), equipment=\(equipmentOptions.count), regions=\(bodyRegionOptions.count), categories=\(categoryOptions.count)")
                
                return (
                    muscles: muscleOptions,
                    equipment: equipmentOptions,
                    bodyRegions: bodyRegionOptions,
                    categories: categoryOptions
                )
            } catch {
                print("❌ [FastMetadataLoader] Failed to fetch metadata: \(error)")
                // 返回空数组而不是抛出错误，让 UI 可以继续渲染
                return (
                    muscles: [],
                    equipment: [],
                    bodyRegions: [],
                    categories: []
                )
            }
        }.value
    }
}

