//
//  ExerciseSelectionView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Exercise Selection View - 运动选择视图
//  ✅ 用于在训练会话中选择并添加运动

import SwiftUI
import SwiftData

/// 运动选择视图
/// ✅ 简化的运动库视图，支持选择模式（选择后回调，不导航到详情页）
struct ExerciseSelectionView: View {
    let onExerciseSelected: (Exercise) -> Void
    let onCancel: () -> Void
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var filterState = ExerciseFilterState()
    @State private var selectedTab: LibraryTab = .all
    
    // ✅ OPTIMIZED: 使用快照策略 - 后台获取数据快照，避免 UI 线程访问 SwiftData 时的数据库锁定
    @State private var muscleOptions: [FilterOptionItem] = []
    @State private var equipmentOptions: [FilterOptionItem] = []
    @State private var bodyRegionOptions: [FilterOptionItem] = []
    @State private var categoryOptions: [FilterOptionItem] = []
    @State private var isFilterLoading = true
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.base) {
                    // Advanced Filter Section
                    Group {
                        if isFilterLoading {
                            // 加载状态
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("加载中...")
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
                                availableBodyRegions: bodyRegionOptions.map { $0.name },
                                availableEquipment: equipmentOptions.map { $0.name },
                                availableMuscles: muscleOptions.map { $0.name }
                            )
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.md)
                    
                    // Library Tabs (All / Favorites / Recents)
                    libraryTabs
                        .padding(.horizontal, Theme.Spacing.base)
                    
                    // Exercise List Content
                    ExerciseListContent(
                        filterState: filterState,
                        selectedTab: selectedTab,
                        equipmentOptions: equipmentOptions,
                        onExerciseSelected: { exerciseId in
                            // ✅ 查找 Exercise 对象并调用回调
                            if let exercise = findExercise(by: exerciseId) {
                                onExerciseSelected(exercise)
                                dismiss()
                            }
                        }
                    )
                }
            }
            .background(Theme.background)
            .navigationTitle("选择运动")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $filterState.searchText, prompt: "搜索运动名称...")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        onCancel()
                        dismiss()
                    }
                    .foregroundStyle(Theme.foreground)
                }
            }
            .task {
                // ✅ OPTIMIZED: 使用 FastMetadataLoader - 非阻塞并行获取
                let container = modelContext.container
                let snapshot = await FastMetadataLoader.load(container: container)
                
                // 在主线程更新 UI 状态
                await MainActor.run {
                    self.muscleOptions = snapshot.muscles
                    self.equipmentOptions = snapshot.equipment
                    self.bodyRegionOptions = snapshot.bodyRegions
                    self.categoryOptions = snapshot.categories
                    self.isFilterLoading = false
                }
            }
        }
    }
    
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
    
    // MARK: - Helper Methods
    
    /// 根据 ID 查找 Exercise 对象
    private func findExercise(by id: String) -> Exercise? {
        let descriptor = FetchDescriptor<Exercise>(
            predicate: #Predicate<Exercise> { $0.id == id }
        )
        return try? modelContext.fetch(descriptor).first
    }
}

#Preview {
    ExerciseSelectionView(
        onExerciseSelected: { exercise in
            print("Selected: \(exercise.name)")
        },
        onCancel: {
            print("Cancelled")
        }
    )
    .modelContainer(for: Exercise.self, inMemory: true)
}

