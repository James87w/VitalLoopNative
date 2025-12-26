//
//  HomeHubView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI
import Auth
import Combine

struct HomeHubView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(WorkoutSessionManager.self) private var sessionManager // ✅ 从环境获取共享的 WorkoutSessionManager
    @State private var streak: Int = 0 // TODO: 从数据计算
    @State private var weeklyVolume: Double = 0 // TODO: 从数据计算
    @State private var weeklyTime: Int = 0 // TODO: 从数据计算
    @State private var currentTime = Date() // ✅ 用于实时更新计时器显示
    
    // 计算属性：从用户元数据获取用户名
    private var userName: String {
        // 1. 尝试从 Supabase 元数据获取 full_name
        if let metadata = authViewModel.currentUser?.userMetadata,
           let name = metadata["full_name"]?.value as? String,
           !name.isEmpty {
            return name
        }
        // 2. 回退到邮箱用户名部分（@ 之前的部分）
        if let email = authViewModel.currentUser?.email,
           let emailName = email.split(separator: "@").first {
            return String(emailName).capitalized
        }
        // 3. 最终回退
        return "Athlete"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.base) {
                    // 7-Day Activity Tracker
                    activityTrackerSection
                    
                    // Summary Cards (2x2 Grid)
                    summaryCardsSection
                    
                    // Quick Actions Grid (2x2) - "Start Free Training" is now first item
                    quickActionsSection
                    
                    // Recent History Preview
                    recentHistorySection
                }
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.top, Theme.Spacing.base)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .background(Theme.background)
            .navigationTitle(greeting)
            .navigationBarTitleDisplayMode(.large)
        }
        // ✅ REMOVED: .fullScreenCover 已移至 RootView 集中管理，避免双重展示冲突
        .onReceive(Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()) { _ in
            // ✅ 实时更新计时器显示（仅在训练进行中时）
            if sessionManager.isActive {
                currentTime = Date()
            }
        }
    }
    
    
    // MARK: - Activity Tracker Section
    private var activityTrackerSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("本周活动")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(weekDays, id: \.dayName) { day in
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(day.dayName)
                            .font(.appSmall)
                            .foregroundColor(Theme.mutedForeground)
                        
                        ZStack {
                            Circle()
                                .fill(day.hasWorkout ? Theme.success : Theme.cardBackground)
                                .frame(width: 40, height: 40)
                            
                            if day.hasWorkout {
                                Image(systemName: "checkmark")
                                    .font(.appSemibold(size: 16))
                                    .foregroundColor(.white)
                            } else {
                                Text(day.dayNumber)
                                    .font(.appSemibold(size: 14))
                                    .foregroundColor(Theme.mutedForeground)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(Theme.Spacing.base)
        .background(Theme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(Theme.border, lineWidth: 1)
        )
        .cornerRadius(Theme.Radius.card)
    }
    
    // MARK: - Summary Cards Section
    private var summaryCardsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: Theme.Spacing.md),
            GridItem(.flexible(), spacing: Theme.Spacing.md)
        ], spacing: Theme.Spacing.md) {
            // Weekly Volume Card
            SummaryCard(
                icon: "chart.line.uptrend.xyaxis",
                value: "\(Int(weeklyVolume))",
                unit: "kg",
                label: "本周总重量",
                iconColor: Theme.primary
            )
            
            // Weekly Time Card
            SummaryCard(
                icon: "clock.fill",
                value: "\(weeklyTime)",
                unit: "分钟",
                label: "本周总时长",
                iconColor: Theme.primary
            )
        }
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("快速操作")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: Theme.Spacing.md),
                GridItem(.flexible(), spacing: Theme.Spacing.md)
            ], spacing: Theme.Spacing.md) {
                // ✅ Position 1-1: Start Free Training Card (Dynamic: Start or Resume)
                startFreeTrainingCard
                
                // Log Diet
                Button(action: {}) {
                    DashboardActionCard(
                        title: "记录饮食",
                        subtitle: "记录卡路里",
                        icon: "fork.knife",
                        iconColor: Theme.secondary,
                        isPlaceholder: true
                    )
                }
                .buttonStyle(.plain)
                
                // Check Health
                Button(action: {}) {
                    DashboardActionCard(
                        title: "查看健康",
                        subtitle: "健康数据",
                        icon: "heart.text.square.fill",
                        iconColor: Theme.destructive,
                        isPlaceholder: true
                    )
                }
                .buttonStyle(.plain)
                
                // Exercise Wiki
                NavigationLink(destination: ExerciseListView()) {
                    DashboardActionCard(
                        title: "动作库",
                        subtitle: "浏览全部",
                        icon: "book.closed.fill",
                        iconColor: Theme.primary
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Start Free Training Card (Grid Item)
    private var startFreeTrainingCard: some View {
        Button(action: {
            if sessionManager.isActive {
                // ✅ 如果训练进行中，恢复训练
                sessionManager.expandSession()
            } else {
                // ✅ 如果未开始，开始新训练
                sessionManager.startFreeSession()
            }
        }) {
            if sessionManager.isActive {
                // ✅ 活跃状态：显示"恢复训练"（使用标准背景，仅通过图标颜色区分）
                DashboardActionCard(
                    title: "训练进行中",
                    subtitle: sessionManager.startedAt != nil ? formatElapsedTime(currentTime.timeIntervalSince(sessionManager.startedAt!)) : "点击恢复",
                    icon: "waveform",
                    iconColor: Color(hex: "10B981")
                    // ✅ 使用默认背景（与"动作库"卡片一致）
                )
            } else {
                // ✅ 非活跃状态：显示"开始自由训练"（使用标准背景，与"动作库"卡片一致）
                DashboardActionCard(
                    title: "开始自由训练",
                    subtitle: "自由添加运动",
                    icon: "play.circle.fill",
                    iconColor: Theme.primary
                    // ✅ 使用默认背景（与"动作库"卡片一致）
                )
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helper Methods
    
    /// 格式化经过的时间
    private func formatElapsedTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    // MARK: - Recent History Section
    private var recentHistorySection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("最近训练")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                Spacer()
                
                // ✅ FIXED: 连接历史记录页面
                NavigationLink(destination: WorkoutHistoryListView()) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text("查看全部")
                            .font(.appSmall)
                            .foregroundColor(Theme.primary)
                        
                        Image(systemName: "chevron.right")
                            .font(.appSmall)
                            .foregroundColor(Theme.primary)
                    }
                }
            }
            
            // Placeholder for recent workout
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "calendar")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Theme.mutedForeground)
                    .frame(width: 40, height: 40)
                    .background(Theme.mutedForeground.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("暂无训练记录")
                        .font(.appSemibold(size: 16))
                        .foregroundColor(Theme.mutedForeground)
                    
                    Text("开始你的第一次训练吧！")
                        .font(.appCaption)
                        .foregroundColor(Theme.mutedForeground)
                }
                
                Spacer()
            }
            .padding(Theme.Spacing.md)
            .background(Theme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(Theme.border, lineWidth: 1)
            )
            .cornerRadius(Theme.Radius.card)
        }
    }
    
    // MARK: - Computed Properties
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return "早上好, \(userName)!"
        } else if hour < 18 {
            return "下午好, \(userName)!"
        } else {
            return "晚上好, \(userName)!"
        }
    }
    
    private var weekDays: [WeekDay] {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let startOfWeek = calendar.date(byAdding: .day, value: -(weekday - 2), to: today) ?? today
        
        let dayNames = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        
        return (0..<7).map { index in
            let date = calendar.date(byAdding: .day, value: index, to: startOfWeek) ?? today
            let dayNumber = calendar.component(.day, from: date)
            let dayName = dayNames[index]
            
            // TODO: 检查这一天是否有训练记录
            let hasWorkout = false
            
            return WeekDay(dayName: dayName, dayNumber: "\(dayNumber)", hasWorkout: hasWorkout)
        }
    }
}

// MARK: - Supporting Types
struct WeekDay {
    let dayName: String
    let dayNumber: String
    let hasWorkout: Bool
}

// MARK: - Summary Card Component
struct SummaryCard: View {
    let icon: String
    let value: String
    let unit: String
    let label: String
    let iconColor: Color
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 40, height: 40)
                .background(iconColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.small))
            
            // Value and Unit
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(value)
                    .font(.appBold(size: 24))
                    .foregroundColor(Theme.foreground)
                
                Text(unit)
                    .font(.appCaption)
                    .foregroundColor(Theme.mutedForeground)
            }
            
            // Label
            Text(label)
                .font(.appSmall)
                .foregroundColor(Theme.mutedForeground)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.base)
        .background(Theme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(Theme.border, lineWidth: 1)
        )
        .cornerRadius(Theme.Radius.card)
    }
}

// MARK: - Quick Action Card Component
struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    var isPlaceholder: Bool = false
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .medium))
                .foregroundColor(isPlaceholder ? Theme.mutedForeground : color)
            
            Text(title)
                .font(.appSemibold(size: 14))
                .foregroundColor(isPlaceholder ? Theme.mutedForeground : Theme.foreground)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .padding(Theme.Spacing.base)
        .background(Theme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(Theme.border, lineWidth: 1)
        )
        .cornerRadius(Theme.Radius.card)
        .opacity(isPlaceholder ? 0.6 : 1.0)
    }
}

#Preview {
    HomeHubView()
}
