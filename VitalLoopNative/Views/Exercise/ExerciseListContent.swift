//
//  ExerciseListContent.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Exercise List Content - 隔离重的 @Query 逻辑
//  ✅ 将 @Query 和列表渲染逻辑提取到独立视图，避免阻塞父视图的 Filter 按钮
//  这确保了即使同步操作触发大量重绘，Filter 按钮也能保持响应

import SwiftUI
import SwiftData

/// 运动列表内容视图
/// ✅ 隔离重的 @Query 逻辑，避免阻塞父视图
/// 在初始同步期间（700+ 插入），此视图会重绘，但不会影响父视图的 Filter 按钮响应性
struct ExerciseListContent: View {
    // ✅ ISOLATED: @Query 在这里，不在父视图中
    // 这确保了父视图（ExerciseListView）不会因为 exercises 的更新而重绘
    @Query(sort: \Exercise.name) private var exercises: [Exercise]
    
    // 从父视图传递的参数
    let filterState: ExerciseFilterState
    let selectedTab: LibraryTab
    let equipmentOptions: [FilterOptionItem]
    let onExerciseSelected: (String) -> Void
    
    // MARK: - Grid Configuration
    
    private let gridColumns = [
        GridItem(.flexible(), spacing: Theme.Spacing.md),
        GridItem(.flexible(), spacing: Theme.Spacing.md)
    ]
    
    // MARK: - Filtered Exercises
    
    private var filteredExercises: [Exercise] {
        var filtered = exercises
        
        // Step 1: Filter by selected tab
        switch selectedTab {
        case .all:
            // Keep all exercises
            break
        case .favorites:
            // Filter to only favorite exercises
            filtered = filtered.filter { $0.isFavorite }
        case .recents:
            // Filter to only exercises with lastViewedAt timestamp
            // Sort by lastViewedAt descending (newest first)
            filtered = filtered
                .filter { $0.lastViewedAt != nil }
                .sorted { exercise1, exercise2 in
                    guard let date1 = exercise1.lastViewedAt,
                          let date2 = exercise2.lastViewedAt else {
                        return false
                    }
                    return date1 > date2 // 降序：最新的在前
                }
        }
        
        // Step 2: Apply search text filter (works within selected tab)
        if !filterState.searchText.isEmpty {
            filtered = filtered.filter { exercise in
                exercise.name.localizedCaseInsensitiveContains(filterState.searchText)
            }
        }
        
        // Step 3: Apply body region filter (works within selected tab)
        if !filterState.selectedBodyRegions.isEmpty {
            filtered = filtered.filter { exercise in
                let muscles = exercise.targetMuscleIds.map { id in
                    TargetMuscleManager.shared.name(for: id).trimmingCharacters(in: .whitespaces)
                }
                .filter { !$0.isEmpty }
                
                return filterState.selectedBodyRegions.contains { region in
                    matchesBodyRegion(region.trimmingCharacters(in: .whitespaces), muscles: muscles)
                }
            }
        }
        
        // Step 4: Apply equipment filter (works within selected tab)
        // ✅ OPTIMIZED: 使用快照数据而不是实时查询，避免数据库访问
        if !filterState.selectedEquipment.isEmpty {
            // 创建 Equipment ID 到名称的映射（使用快照数据）
            let equipmentMap = Dictionary(uniqueKeysWithValues: equipmentOptions.map { ($0.id, $0.name) })
            
            filtered = filtered.filter { exercise in
                let equipment = exercise.equipmentIds.compactMap { id in
                    equipmentMap[id]?.trimmingCharacters(in: .whitespaces)
                }
                let equipmentLower = Set(equipment.map { $0.lowercased() })
                let selectedLower = Set(filterState.selectedEquipment.map { $0.lowercased() })
                
                return !equipmentLower.isDisjoint(with: selectedLower)
            }
        }
        
        // Step 5: Apply muscle filter (works within selected tab)
        if !filterState.selectedMuscles.isEmpty {
            filtered = filtered.filter { exercise in
                let muscles = exercise.targetMuscleIds.map { id in
                    TargetMuscleManager.shared.name(for: id).trimmingCharacters(in: .whitespaces)
                }
                .filter { !$0.isEmpty }
                let musclesLower = Set(muscles.map { $0.lowercased() })
                let selectedLower = Set(filterState.selectedMuscles.map { $0.lowercased() })
                
                return !musclesLower.isDisjoint(with: selectedLower)
            }
        }
        
        return filtered
    }
    
    // MARK: - Helper Methods
    
    private func matchesBodyRegion(_ region: String, muscles: [String]) -> Bool {
        let regionLower = region.lowercased().trimmingCharacters(in: .whitespaces)
        
        switch regionLower {
        case "upper body":
            return muscles.contains { muscle in
                let m = muscle.lowercased().trimmingCharacters(in: .whitespaces)
                return m.contains("chest") || m.contains("back") || 
                       m.contains("shoulder") || m.contains("bicep") || 
                       m.contains("tricep") || m.contains("arm") ||
                       m.contains("胸部") || m.contains("背部") || 
                       m.contains("肩膀") || m.contains("二头") || 
                       m.contains("三头") || m.contains("手臂")
            }
        case "lower body":
            return muscles.contains { muscle in
                let m = muscle.lowercased().trimmingCharacters(in: .whitespaces)
                return m.contains("quad") || m.contains("hamstring") || 
                       m.contains("glute") || m.contains("calf") || 
                       m.contains("leg") || m.contains("thigh") ||
                       m.contains("大腿") || m.contains("小腿") || 
                       m.contains("臀部") || m.contains("股四") ||
                       m.contains("腿")
            }
        case "core":
            return muscles.contains { muscle in
                let m = muscle.lowercased().trimmingCharacters(in: .whitespaces)
                return m.contains("abs") || m.contains("core") || 
                       m.contains("abdominal") || m.contains("侧腹") ||
                       m.contains("腹部") || m.contains("核心")
            }
        case "full body":
            return true // 匹配所有运动
        default:
            return false
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        if filteredExercises.isEmpty {
            ContentUnavailableView(
                "未找到运动",
                systemImage: "magnifyingglass",
                description: Text(filterState.searchText.isEmpty ? "请尝试搜索或选择不同过滤条件" : "尝试调整搜索条件")
            )
            .frame(maxHeight: .infinity)
        } else {
            LazyVGrid(columns: gridColumns, spacing: Theme.Spacing.md) {
                ForEach(filteredExercises) { exercise in
                    // ✅ FIXED: 使用 Button 触发回调，而不是直接设置状态
                    Button(action: {
                        onExerciseSelected(exercise.id)
                    }) {
                        ExerciseCardView(exercise: exercise)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.lg)
        }
    }
}

