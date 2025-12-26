//
//  WorkoutDetailView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Workout Detail View - 训练详情页面
//  ✅ 基于 React 实现，显示训练会话的详细统计和分组运动列表

import SwiftUI
import SwiftData

/// 训练详情视图
/// ✅ 显示训练会话的统计信息（时长、总重量、PR 数量等）
/// ✅ 按运动分组显示所有组数
struct WorkoutDetailView: View {
    let workout: Workout
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // ✅ 查询所有 Exercise，用于根据 exerciseId 查找运动名称
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    
    // ✅ 训练项目（从 workout.items 获取）
    private var workoutItems: [WorkoutItem] {
        workout.items ?? []
    }
    
    // ✅ 按运动分组的训练项目
    private var groupedByExercise: [(exercise: Exercise?, items: [WorkoutItem])] {
        let exerciseMap = Dictionary(uniqueKeysWithValues: allExercises.map { ($0.id, $0) })
        
        let grouped = Dictionary(grouping: workoutItems) { $0.exerciseId }
        
        return grouped.map { (exerciseId, items) in
            let exercise = exerciseMap[exerciseId]
            // 按 createdAt 或 setOrder 排序
            let sortedItems = items.sorted { item1, item2 in
                if let order1 = item1.workoutSets.first?.setOrder,
                   let order2 = item2.workoutSets.first?.setOrder {
                    return order1 < order2
                }
                return item1.createdAt < item2.createdAt
            }
            return (exercise: exercise, items: sortedItems)
        }.sorted { group1, group2 in
            // 按第一个 item 的创建时间排序
            let time1 = group1.items.first?.createdAt ?? Date.distantPast
            let time2 = group2.items.first?.createdAt ?? Date.distantPast
            return time1 < time2
        }
    }
    
    // ✅ 训练时长（从 startedAt 到 completedAt）
    private var duration: TimeInterval? {
        guard let completedAt = workout.completedAt else { return nil }
        return completedAt.timeIntervalSince(workout.startedAt)
    }
    
    // ✅ 总重量（所有 weight * reps 的总和）
    private var totalVolume: Double {
        workoutItems.reduce(0) { total, item in
            let weight = item.effectiveWeight ?? 0
            let reps = item.effectiveReps ?? 0
            return total + (weight * Double(reps))
        }
    }
    
    // ✅ 总组数
    private var totalSets: Int {
        workoutItems.count
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.base) {
                // Header Stats Section
                headerStatsSection
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.base)
                
                // Exercises List Section
                exercisesListSection
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.bottom, Theme.Spacing.xl)
            }
        }
        .background(Theme.background)
        .navigationTitle(workout.name ?? "训练详情")
        .navigationBarTitleDisplayMode(.inline) // ✅ FIXED: 使用 inline 模式，防止导航动画跳跃
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("完成") {
                    dismiss()
                }
                .foregroundStyle(Theme.primary)
            }
        }
    }
    
    // MARK: - Header Stats Section
    
    private var headerStatsSection: some View {
        VStack(spacing: Theme.Spacing.md) {
            // Date & Time
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(formatDate(workout.startedAt))
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.foreground)
                    
                    Text(formatTime(workout.startedAt))
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.mutedForeground)
                }
                
                Spacer()
            }
            
            // Stats Grid
            HStack(spacing: Theme.Spacing.md) {
                // Duration
                StatCard(
                    icon: "clock.fill",
                    title: "时长",
                    value: formatDuration(duration),
                    color: Theme.primary
                )
                
                // Total Volume
                StatCard(
                    icon: "scalemass.fill",
                    title: "总重量",
                    value: formatVolume(totalVolume),
                    color: Theme.secondary
                )
                
                // Total Sets
                StatCard(
                    icon: "list.bullet",
                    title: "总组数",
                    value: "\(totalSets)",
                    color: Theme.success
                )
            }
        }
        .padding(Theme.Spacing.base)
        .background(
            Color(hex: "1C1C1E")
                .opacity(0.6)
                .overlay(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.02),
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .cornerRadius(Theme.Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.md)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Exercises List Section
    
    private var exercisesListSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if groupedByExercise.isEmpty {
                // Empty State
                ContentUnavailableView(
                    "暂无训练记录",
                    systemImage: "figure.run",
                    description: Text("这个训练会话没有记录任何运动")
                )
                .padding(.vertical, Theme.Spacing.xl)
            } else {
                ForEach(Array(groupedByExercise.enumerated()), id: \.offset) { index, group in
                    ExerciseGroupSection(
                        exercise: group.exercise,
                        items: group.items
                    )
                }
            }
        }
    }
    
    // MARK: - Formatting Helpers
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func formatDuration(_ duration: TimeInterval?) -> String {
        guard let duration = duration else { return "未知" }
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else {
            return "\(minutes)分钟"
        }
    }
    
    private func formatVolume(_ volume: Double) -> String {
        if volume >= 1000 {
            return String(format: "%.1f 吨", volume / 1000.0)
        } else {
            return String(format: "%.1f kg", volume)
        }
    }
}

// MARK: - Stat Card Component

/// 统计卡片组件
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.15))
                .cornerRadius(Theme.Radius.small)
            
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            Text(title)
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.background.opacity(0.3))
        .cornerRadius(Theme.Radius.small)
    }
}

// MARK: - Exercise Group Section

/// 运动分组视图（一个运动及其所有组数）
struct ExerciseGroupSection: View {
    let exercise: Exercise?
    let items: [WorkoutItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // Exercise Header
            HStack(spacing: Theme.Spacing.sm) {
                // Exercise Icon
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 36, height: 36)
                    .background(Theme.primary.opacity(0.15))
                    .cornerRadius(Theme.Radius.small)
                
                // Exercise Name
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise?.name ?? "未知运动")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.foreground)
                    
                    Text("\(items.count) 组")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.mutedForeground)
                }
                
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            
            // Sets List
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    WorkoutSetRow(
                        item: item,
                        setNumber: index + 1
                    )
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .background(
            Color(hex: "1C1C1E")
                .opacity(0.6)
                .overlay(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.02),
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .cornerRadius(Theme.Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.md)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

// MARK: - Workout Set Row

/// 单组训练行视图
struct WorkoutSetRow: View {
    let item: WorkoutItem
    let setNumber: Int
    
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            // Set Number
            Text("\(setNumber)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
                .frame(width: 24, height: 24)
                .background(Theme.mutedForeground.opacity(0.1))
                .cornerRadius(4)
            
            // Set Type Badge (if available)
            if let setType = item.setType, setType != "normal" {
                Text(setType == "warmup" ? "热身" : setType)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, 2)
                    .background(setType == "warmup" ? Color.orange : Theme.primary)
                    .cornerRadius(4)
            }
            
            // Weight & Reps
            if let weight = item.effectiveWeight, let reps = item.effectiveReps {
                Text("\(formatWeight(weight)) × \(reps)")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            } else if let weight = item.effectiveWeight {
                Text("\(formatWeight(weight))")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            } else if let reps = item.effectiveReps {
                Text("\(reps) 次")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            }
            
            // Distance
            if let distance = item.distance {
                Text("\(formatDistance(distance))")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
            }
            
            // Duration
            if let duration = item.duration {
                Text("\(formatDuration(duration))")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
            }
            
            Spacer()
            
            // Notes (if available)
            if let notes = item.workoutSets.first?.notes, !notes.isEmpty {
                Image(systemName: "note.text")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Theme.mutedForeground.opacity(0.6))
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.background.opacity(0.5))
        .cornerRadius(Theme.Radius.small)
    }
    
    // MARK: - Formatting Helpers
    
    private func formatWeight(_ weight: Double) -> String {
        if weight >= 1000 {
            return String(format: "%.1f kg", weight / 1000.0)
        } else {
            return String(format: "%.1f kg", weight)
        }
    }
    
    private func formatDistance(_ distance: Double) -> String {
        if distance >= 1000 {
            return String(format: "%.2f km", distance / 1000.0)
        } else {
            return String(format: "%.0f m", distance)
        }
    }
    
    private func formatDuration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%d:%02d", minutes, secs)
        }
    }
}

