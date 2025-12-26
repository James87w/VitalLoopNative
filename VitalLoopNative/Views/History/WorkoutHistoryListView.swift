//
//  WorkoutHistoryListView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Workout History List View - 全局训练历史记录
//  ✅ 显示所有完成的训练会话，按日期排序

import SwiftUI
import SwiftData

/// 全局训练历史记录视图
/// ✅ 显示所有训练会话的列表，按开始时间降序排列
struct WorkoutHistoryListView: View {
    // ✅ 查询所有训练会话，按开始时间降序排列（最新的在前）
    @Query(sort: \Workout.startedAt, order: .reverse) private var allWorkouts: [Workout]
    
    // ✅ 过滤后的训练会话（只显示已完成的）
    private var completedWorkouts: [Workout] {
        allWorkouts.filter { $0.status == "completed" }
    }
    
    // ✅ 按日期分组的训练会话（按天分组）
    private var groupedWorkouts: [(date: Date, workouts: [Workout])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: completedWorkouts) { workout in
            calendar.startOfDay(for: workout.startedAt)
        }
        return grouped.sorted { $0.key > $1.key }
            .map { (date: $0.key, workouts: $0.value) }
    }
    
    // ✅ 按月份分组的训练会话（可选：用于更高级的分组）
    private var groupedWorkoutsByMonth: [(month: String, workouts: [Workout])] {
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy年MM月"
        dateFormatter.locale = Locale(identifier: "zh_CN")
        
        let grouped = Dictionary(grouping: completedWorkouts) { workout in
            calendar.dateInterval(of: .month, for: workout.startedAt)?.start ?? workout.startedAt
        }
        return grouped.sorted { $0.key > $1.key }
            .map { (month: dateFormatter.string(from: $0.key), workouts: $0.value) }
    }
    
    var body: some View {
        List {
            if completedWorkouts.isEmpty {
                // Empty State
                ContentUnavailableView(
                    "暂无训练记录",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("完成训练后，你的历史记录将显示在这里")
                )
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            } else {
                // Workout List
                ForEach(groupedWorkouts, id: \.date) { group in
                    Section {
                        ForEach(group.workouts, id: \.id) { workout in
                            // ✅ FIXED: 使用 ZStack 技术隐藏系统箭头，保留自定义设计
                            ZStack {
                                // 1. 视觉内容（自定义卡片）
                                WorkoutHistoryRowContent(workout: workout)
                                
                                // 2. 透明的导航触发器（隐藏系统箭头）
                                NavigationLink {
                                    // ✅ FIXED: 导航到 WorkoutDetailView
                                    WorkoutDetailView(workout: workout)
                                } label: {
                                    EmptyView()
                                }
                                .opacity(0) // 隐藏系统箭头和默认样式
                            }
                            .listRowSeparator(.hidden) // 移除分隔线
                            .listRowInsets(EdgeInsets(
                                top: Theme.Spacing.xs,
                                leading: Theme.Spacing.base,
                                bottom: Theme.Spacing.xs,
                                trailing: Theme.Spacing.base
                            ))
                            .listRowBackground(Color.clear) // 透明背景，让卡片背景显示
                        }
                    } header: {
                        WorkoutHistorySectionHeader(date: group.date)
                    }
                }
            }
        }
        .listStyle(.plain) // ✅ 使用 plain 样式，避免分组样式干扰
        .navigationTitle("训练历史")
        .navigationBarTitleDisplayMode(.inline) // ✅ FIXED: 使用 inline 模式，防止导航动画跳跃
        .background(Theme.background)
    }
}

// MARK: - Workout History Row

/// 单条训练历史记录行内容（纯视觉组件，不包含 NavigationLink）
/// ✅ 分离视觉内容和导航逻辑，避免双箭头问题
struct WorkoutHistoryRowContent: View {
    let workout: Workout
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }
    
    private var duration: TimeInterval? {
        guard let completedAt = workout.completedAt else { return nil }
        return completedAt.timeIntervalSince(workout.startedAt)
    }
    
    private var durationString: String {
        guard let duration = duration else { return "" }
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else {
            return "\(minutes)分钟"
        }
    }
    
    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Icon
            Image(systemName: "figure.run")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(Theme.primary)
                .frame(width: 44, height: 44)
                .background(Theme.primary.opacity(0.15))
                .cornerRadius(Theme.Radius.md)
            
            // Content
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                // Workout Name
                Text(workout.name ?? "未命名训练")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                // Metadata
                HStack(spacing: Theme.Spacing.sm) {
                    // Time
                    Label(dateFormatter.string(from: workout.startedAt), systemImage: "clock")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.mutedForeground)
                    
                    // Duration
                    if !durationString.isEmpty {
                        Text("•")
                            .foregroundStyle(Theme.mutedForeground.opacity(0.6))
                        Label(durationString, systemImage: "timer")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                    }
                }
            }
            
            Spacer()
            
            // ✅ 箭头（更明显的灰色）
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.mutedForeground.opacity(0.8))
        }
        .padding(.vertical, 12) // ✅ 增加垂直内边距，让卡片更舒适
        .padding(.horizontal, Theme.Spacing.base)
        .background(
            // ✅ 使用更明显的背景色，与黑色背景形成对比
            Color(hex: "1C1C1E")
                .opacity(0.6)
                .overlay(
                    // 添加微妙的渐变，增强视觉层次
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
            // 添加微妙的边框，增强卡片边界
            RoundedRectangle(cornerRadius: Theme.Radius.md)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Workout History Section Header

/// 训练历史分组标题
struct WorkoutHistorySectionHeader: View {
    let date: Date
    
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
    
    private var isYesterday: Bool {
        Calendar.current.isDateInYesterday(date)
    }
    
    private var headerText: String {
        if isToday {
            return "今天"
        } else if isYesterday {
            return "昨天"
        } else {
            return dateFormatter.string(from: date)
        }
    }
    
    var body: some View {
        Text(headerText)
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(Theme.foreground)
            .textCase(nil)
    }
}

