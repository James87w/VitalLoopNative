//
//  ExerciseHistoryView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Exercise History View - 显示运动历史记录
//  ✅ 适配新架构：扁平化 Items, Int 类型 Distance, Int 类型 SetTypeId
//  ✅ SetTypeId 映射：1=Warmup, 2=Normal, 3=Drop, 4=Failure, 5=AMRAP

import SwiftUI
import SwiftData

/// 运动历史记录视图
struct ExerciseHistoryView: View {
    let exerciseId: String
    
    // ✅ 查询所有 workout_items，按时间倒序
    @Query(sort: \WorkoutItem.createdAt, order: .reverse) private var allWorkoutItems: [WorkoutItem]
    @Environment(\.modelContext) private var modelContext
    
    // ✅ 过滤后的历史记录（仅包含指定 exercise_id 且已完成的组）
    private var filteredItems: [WorkoutItem] {
        allWorkoutItems.filter { $0.exerciseId == exerciseId && $0.completion == 1 }
    }
    
    // ✅ 按日期分组的历史记录
    private var groupedHistory: [(date: Date, items: [WorkoutItem])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredItems) { item in
            calendar.startOfDay(for: item.createdAt)
        }
        return grouped.sorted { $0.key > $1.key }
            .map { (date: $0.key, items: $0.value) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.base) {
            // Header
            HStack {
                Text("你的历史")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                Spacer()
                
                if !filteredItems.isEmpty {
                    Text("\(filteredItems.count) 组记录")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.mutedForeground)
                }
            }
            .padding(.horizontal, Theme.Spacing.base)
            .padding(.top, Theme.Spacing.base)
            
            if filteredItems.isEmpty {
                // Empty State
                emptyStateView
            } else {
                // History List
                ScrollView {
                    LazyVStack(spacing: Theme.Spacing.md) {
                        ForEach(groupedHistory, id: \.date) { group in
                            HistoryDaySection(date: group.date, items: group.items)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.bottom, Theme.Spacing.lg)
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Theme.mutedForeground.opacity(0.4))
            
            Text("暂无历史记录")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
            
            Text("完成训练后，你的历史记录将显示在这里")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.mutedForeground.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.xl)
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
        .padding(.horizontal, Theme.Spacing.base)
    }
}

// MARK: - History Day Section

/// 单日历史记录分组视图
struct HistoryDaySection: View {
    let date: Date
    let items: [WorkoutItem]
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // Date Header
            HStack {
                Text(isToday ? "今天" : dateFormatter.string(from: date))
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                Spacer()
                
                Text("\(items.count) 组")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            
            // Workout Items
            VStack(spacing: Theme.Spacing.xs) {
                // 组内排序：按时间顺序
                ForEach(items.sorted(by: { $0.createdAt < $1.createdAt }), id: \.id) { item in
                    HistoryItemRow(item: item)
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
    }
}

// MARK: - History Item Row

/// 单条历史记录行视图
struct HistoryItemRow: View {
    let item: WorkoutItem
    
    // Set Type Mapping
    // 1=Warmup, 2=Normal, 3=Drop, 4=Failure, 5=AMRAP
    private var setTypeInfo: (text: String, color: Color)? {
        switch item.setTypeId {
        case 1: return ("WARM", .orange)
        case 3: return ("递减", .blue)
        case 4: return ("力竭", .red)
        case 5: return ("AMRAP", .yellow)
        default: return nil // Normal (2) or nil does not show badge
        }
    }
    
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            // Set Type Badge
            if let info = setTypeInfo {
                Text(info.text)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(info.color)
                    .cornerRadius(4)
            }
            
            // Weight & Reps
            // 优先显示重量+次数，这最常见
            if let weight = item.weight, let reps = item.reps {
                Text("\(formatWeight(weight)) × \(reps)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            } 
            // 只有重量 (极少见，但在 SwiftData 可选类型下可能发生)
            else if let weight = item.weight {
                Text("\(formatWeight(weight))")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            } 
            // 只有次数 (自重训练)
            else if let reps = item.reps {
                Text("\(reps) 次")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
            }
            
            // Distance (Int 类型)
            if let distance = item.distance, distance > 0 {
                Text("\(formatDistance(distance))")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
            }
            
            // Duration
            if let duration = item.duration, duration > 0 {
                Text("\(formatDuration(duration))")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
            }
            
            Spacer()
            
            // Time
            Text(formatTime(item.createdAt))
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.background.opacity(0.5))
        .cornerRadius(Theme.Radius.small)
    }
    
    // MARK: - Formatting Helpers
    
    private func formatWeight(_ weight: Double) -> String {
        // 如果是整数，不显示小数点
        if floor(weight) == weight {
            return String(format: "%.0f kg", weight)
        } else {
            return String(format: "%.1f kg", weight)
        }
    }
    
    private func formatDistance(_ distance: Int) -> String {
        if distance >= 1000 {
            return String(format: "%.2f km", Double(distance) / 1000.0)
        } else {
            return String(format: "%d m", distance)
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
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}