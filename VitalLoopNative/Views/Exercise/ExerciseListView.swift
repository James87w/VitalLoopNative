//
//  ExerciseListView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI
import SwiftData

// MARK: - Library Tab Enum

enum LibraryTab: String, CaseIterable {
    case all = "All"
    case favorites = "Favorites"
    case recents = "Recents"
}

// MARK: - Identifiable String Wrapper

/// 用于 Sheet 的 Identifiable 包装器
/// ✅ 因为 String 不直接符合 Identifiable，需要包装
struct IdentifiableString: Identifiable {
    let id: String
}

struct ExerciseListView: View {
    // ✅ ISOLATED: @Query 已移除，现在在 ExerciseListContent 中
    // 这确保了父视图不会因为 exercises 的更新而重绘，Filter 按钮保持响应
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var categoryManager = ExerciseCategoryManager.shared
    @State private var muscleManager = TargetMuscleManager.shared
    @State private var filterState = ExerciseFilterState()
    @State private var selectedTab: LibraryTab = .all
    
    // ✅ FIXED: 使用 Sheet 模态展示，不受父视图重绘影响
    @State private var selectedExerciseId: String?
    
    // ✅ OPTIMIZED: 使用快照策略 - 后台获取数据快照，避免 UI 线程访问 SwiftData 时的数据库锁定
    // 这些是普通 Swift 结构体，存储在内存中，即使同步操作锁定数据库也不会阻塞 UI
    @State private var muscleOptions: [FilterOptionItem] = []
    @State private var equipmentOptions: [FilterOptionItem] = []
    @State private var bodyRegionOptions: [FilterOptionItem] = []
    @State private var categoryOptions: [FilterOptionItem] = []
    @State private var isFilterLoading = true
    
    // MARK: - Library Tabs UI
    
    private var libraryTabs: some View {
        Picker("Library Tab", selection: $selectedTab) {
            ForEach(LibraryTab.allCases, id: \.self) { tab in
                Text(tab.rawValue)
                    .tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .padding(.vertical, Theme.Spacing.sm)
    }
    
    var body: some View {
        // ✅ FIXED: 使用 Sheet 模态展示，不受父视图重绘影响
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.base) {
                    // Advanced Filter Section
                    // ✅ OPTIMIZED: 使用快照数据，零数据库访问，零锁定等待
                    Group {
                        if isFilterLoading {
                            // 加载状态（仅在首次加载时显示）
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Loading filters...")
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundStyle(Theme.mutedForeground)
                            }
                            .padding(Theme.Spacing.base)
                            .frame(maxWidth: .infinity)
                            .background(Theme.cardBackground)
                            .cornerRadius(Theme.Radius.card)
                        } else {
                            ExerciseFilterView(
                                filterState: $filterState,
                                availableBodyRegions: bodyRegionOptions.map { $0.name }, // Direct from snapshot, no DB access
                                availableEquipment: equipmentOptions.map { $0.name }, // Direct from snapshot, no DB access
                                availableMuscles: muscleOptions.map { $0.name } // Direct from snapshot, no DB access
                            )
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.md)
                    
                    // Library Tabs (All / Favorites / Recents)
                    libraryTabs
                        .padding(.horizontal, Theme.Spacing.base)
                    
                    // ✅ ISOLATED: Exercise List Content - 重的 @Query 逻辑在这里
                    // 即使同步操作触发大量重绘，也不会影响父视图的 Filter 按钮响应性
                    ExerciseListContent(
                        filterState: filterState,
                        selectedTab: selectedTab,
                        equipmentOptions: equipmentOptions,
                        onExerciseSelected: { exerciseId in
                            selectedExerciseId = exerciseId
                        }
                    )
                }
            }
            .background(Theme.background)
            .navigationTitle("运动库")
            .searchable(text: $filterState.searchText, prompt: "搜索运动名称...")
            // ✅ FIXED: 使用 Sheet 模态展示，不受父视图重绘影响
            .sheet(item: Binding(
                get: { selectedExerciseId.map { IdentifiableString(id: $0) } },
                set: { selectedExerciseId = $0?.id }
            )) { item in
                NavigationStack {
                    ExerciseDetailContainer(exerciseId: item.id)
                }
            }
            .task {
                await categoryManager.loadFromDatabase()
                await muscleManager.loadFromDatabase()
            }
            .task {
                // ✅ OPTIMIZED: 使用 FastMetadataLoader - 非阻塞并行获取
                // 完全绕过 DatabaseActor 的串行队列，使用独立的 ModelContext 和 Task.detached
                // 这确保了即使同步操作正在占用 DatabaseActor，UI 也能立即获取数据
                let container = modelContext.container
                
                let startTime = Date()
                print("⚡ [ExerciseListView] Starting parallel metadata fetch...")
                
                // ✅ 使用 FastMetadataLoader，完全绕过 DatabaseActor
                let snapshot = await FastMetadataLoader.load(container: container)
                
                // 在主线程更新 UI 状态
                await MainActor.run {
                    self.muscleOptions = snapshot.muscles
                    self.equipmentOptions = snapshot.equipment
                    self.bodyRegionOptions = snapshot.bodyRegions
                    self.categoryOptions = snapshot.categories
                    self.isFilterLoading = false
                    
                    let totalTime = Date().timeIntervalSince(startTime) * 1000
                    print("⚡ [ExerciseListView] ✅ UI updated in \(String(format: "%.2f", totalTime))ms")
                }
            }
            // ✅ REMOVED: loadFilterOptions() 已删除，现在使用 @Query 直接从 SwiftData 查询
            // ✅ OPTIMIZED: 过滤器选项现在通过 @Query 实时查询，无需计算，性能更好
            // ✅ REMOVED: 同步任务已移至应用级别 (VitalLoopNativeApp.swift)
            // 这样可以避免视图生命周期变化时取消网络请求，导致 -999 错误
            // ✅ FIXED: 添加空数据检查，如果元数据未同步，显示提示
            // ✅ UPDATED: 使用快照数据检查
            .overlay(alignment: .top) {
                if !isFilterLoading && muscleOptions.isEmpty && equipmentOptions.isEmpty && bodyRegionOptions.isEmpty {
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("No filter options available")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                        Text("Check sync status")
                            .font(.system(size: 10, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground.opacity(0.7))
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.cardBackground.opacity(0.8))
                    .cornerRadius(Theme.Radius.small)
                    .padding(.top, Theme.Spacing.lg)
                }
            }
            // ✅ REMOVED: 同步状态 overlay
            // 同步现在在应用级别进行，视图不需要显示同步状态
            // 这样可以避免视图生命周期变化时取消网络请求
        }
    }
    
}

// MARK: - 搜索栏组件
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("搜索运动名称...", text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - 类别筛选器
struct CategoryFilterView: View {
    @Binding var selectedCategory: ExerciseCategory?
    let categories: [ExerciseCategory]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // 全部选项
                CategoryChip(
                    title: "全部",
                    emoji: "🏋️",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                // 类别选项
                ForEach(categories) { category in
                    CategoryChip(
                        title: category.displayName,
                        emoji: category.emoji,
                        isSelected: selectedCategory?.id == category.id
                    ) {
                        selectedCategory = selectedCategory?.id == category.id ? nil : category
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

// MARK: - 类别芯片
struct CategoryChip: View {
    let title: String
    let emoji: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(emoji)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Theme.primary : Theme.secondary.opacity(0.3))
            .foregroundColor(isSelected ? .white : Theme.foreground)
            .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Muscle Filter Chip

struct MuscleFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(isSelected ? .white : Theme.foreground)
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.vertical, Theme.Spacing.sm)
                .background(
                    Capsule()
                        .fill(isSelected ? Theme.primary : Theme.secondary.opacity(0.3))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 运动行视图
struct ExerciseRowView: View {
    let exercise: Exercise
    
    var body: some View {
        HStack(spacing: 12) {
            // 类别图标
            if let category = ExerciseCategoryManager.shared.category(for: exercise.categoryId) {
                Text(category.emoji)
                    .font(.title2)
                    .frame(width: 40, height: 40)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
            
            // 运动信息
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    if let category = ExerciseCategoryManager.shared.category(for: exercise.categoryId) {
                        Text(category.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if !exercise.targetMuscleIds.isEmpty {
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Text(targetMusclesText)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    private var targetMusclesText: String {
        let muscles = exercise.targetMuscleIds.prefix(2).map { TargetMuscle.name(for: $0) }
        return muscles.joined(separator: ", ")
    }
}

#Preview {
    MainActor.assumeIsolated {
        let schema = Schema([Exercise.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        
        return ExerciseListView()
            .modelContainer(container)
    }
}

// MARK: - Helper Functions (File Scope)
// ✅ REMOVED: equipmentName(for:) 函数已删除，现在使用 SwiftData Equipment 模型
// 所有设备名称都从 Supabase 同步到本地 SwiftData，不再使用硬编码值

