//
//  TrainingHubView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI
import SwiftData
import Combine

struct TrainingHubView: View {
    @Environment(WorkoutSessionManager.self) private var sessionManager // ✅ 从环境获取共享的 WorkoutSessionManager
    @Query(sort: \WorkoutTemplate.name) private var templates: [WorkoutTemplate]
    @Environment(AuthViewModel.self) private var authViewModel
    @State private var currentTime = Date() // ✅ 用于实时更新计时器显示
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    // ✅ Top Dashboard: 2-Column Grid (Start Free Training + My Templates)
                    topDashboardGrid
                    
                    // Section 2: My Templates (Detailed List - if templates exist)
                    if !templates.isEmpty {
                        templatesListSection
                    }
                    
                    // Resources Section
                    resourcesSection
                }
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.top, Theme.Spacing.base)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .background(Theme.background)
            .navigationTitle("训练中心")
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
    
    // MARK: - Top Dashboard Grid (2-Column)
    
    private var topDashboardGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: Theme.Spacing.md),
            GridItem(.flexible(), spacing: Theme.Spacing.md)
        ], spacing: Theme.Spacing.md) {
            // ✅ Card 1 (Left): Start Free Training
            startFreeTrainingCard
            
            // ✅ Card 2 (Right): My Templates
            myTemplatesCard
        }
    }
    
    // MARK: - Start Free Training Card
    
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
                    subtitle: "快速开始，无需计划",
                    icon: "play.circle.fill",
                    iconColor: Theme.primary
                    // ✅ 使用默认背景（与"动作库"卡片一致）
                )
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - My Templates Card
    
    private var myTemplatesCard: some View {
        NavigationLink(destination: templatesListView) {
            DashboardActionCard(
                title: "我的模板",
                subtitle: templates.isEmpty ? "创建模板" : "\(templates.count) 个模板",
                icon: "list.bullet.rectangle",
                iconColor: Theme.primary
                // ✅ 使用默认背景（与"动作库"卡片一致）
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Templates List View (Navigation Destination)
    
    private var templatesListView: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.md) {
                if templates.isEmpty {
                    // Empty State
                    VStack(spacing: Theme.Spacing.md) {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.system(size: 64, weight: .light))
                            .foregroundStyle(Theme.mutedForeground.opacity(0.5))
                        
                        Text("暂无模板")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.foreground)
                        
                        Text("创建你的第一个训练模板")
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.xxl)
                } else {
                    ForEach(templates, id: \.id) { template in
                        Button(action: {
                            sessionManager.startTemplateSession(template: template)
                        }) {
                            TemplateCard(template: template) {
                                sessionManager.startTemplateSession(template: template)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(Theme.Spacing.base)
        }
        .background(Theme.background)
        .navigationTitle("我的模板")
        .navigationBarTitleDisplayMode(.large)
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
    
    // MARK: - Templates List Section (Detailed View)
    
    private var templatesListSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("我的模板")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                Spacer()
                
                if !templates.isEmpty {
                    Text("\(templates.count) 个")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.mutedForeground)
                }
            }
            
            if templates.isEmpty {
                // Empty State - Create Template Placeholder
                Button(action: {
                    // TODO: Navigate to template creation
                }) {
                    VStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: "plus.circle.dashed")
                            .font(.system(size: 32, weight: .light))
                            .foregroundStyle(Theme.mutedForeground.opacity(0.6))
                        
                        Text("创建你的第一个模板")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.foreground)
                        
                        Text("保存常用训练计划，快速开始")
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .padding(Theme.Spacing.base)
                    .background(
                        Color(hex: "1C1C1E")
                            .opacity(0.6)
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Radius.md)
                                    .stroke(Theme.border.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5]))
                            )
                    )
                    .cornerRadius(Theme.Radius.md)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.md) {
                        ForEach(templates, id: \.id) { template in
                            TemplateCard(template: template) {
                                sessionManager.startTemplateSession(template: template)
                            }
                        }
                    }
                    .padding(.horizontal, 1) // Compensate for ScrollView padding
                }
            }
        }
    }
    
    // MARK: - Action Grid Section (Legacy - Keep for now)
    private var actionGridSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: Theme.Spacing.md),
            GridItem(.flexible(), spacing: Theme.Spacing.md)
        ], spacing: Theme.Spacing.md) {
            // Slot 1-1: Today's Plan / Workout
            TrainingHubCard(
                title: "Workout",
                subtitle: "开始训练",
                icon: "figure.run",
                color: Theme.primary,
                isActive: sessionManager.isActive, // ✅ FIXED: 使用 sessionManager.isActive
                isPlaceholder: false
            )
            
            // Slot 1-2: Free Workout / Plan
            TrainingHubCard(
                title: "Plan",
                subtitle: "训练计划",
                icon: "calendar",
                color: Theme.primary,
                isActive: false,
                isPlaceholder: false
            )
            
            // Slot 2-1: My Routines
            TrainingHubCard(
                title: "My Routines",
                subtitle: "我的计划",
                icon: "list.bullet.rectangle",
                color: Theme.primary,
                isActive: false,
                isPlaceholder: false
            )
            
            // Slot 2-2: AI Coach (Placeholder)
            TrainingHubCard(
                title: "AI Coach",
                subtitle: "即将推出",
                icon: "sparkles",
                color: Theme.mutedForeground,
                isActive: false,
                isPlaceholder: true
            )
        }
    }
    
    // MARK: - Resources Section
    private var resourcesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Resources")
                .font(.appSemibold(size: 14))
                .foregroundColor(Theme.foreground)
            
            VStack(spacing: Theme.Spacing.sm) {
                // Exercise Wiki (动作库)
                NavigationLink(destination: ExerciseListView()) {
                    ResourceListItem(
                        icon: "book.closed.fill",
                        title: "Exercise Wiki",
                        subtitle: "动作库",
                        iconColor: Theme.primary
                    )
                }
                .buttonStyle(.plain)
                
                // History (历史记录)
                NavigationLink(destination: WorkoutHistoryListView()) {
                    ResourceListItem(
                        icon: "clock.arrow.circlepath",
                        title: "History",
                        subtitle: "历史记录",
                        iconColor: Theme.primary
                    )
                }
                .buttonStyle(.plain)
                
                // Analytics (数据分析)
                Button(action: {}) {
                    ResourceListItem(
                        icon: "chart.bar.fill",
                        title: "Analytics",
                        subtitle: "数据分析",
                        iconColor: Theme.primary,
                        isPlaceholder: true
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Training Hub Card Component
struct TrainingHubCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    var isActive: Bool = false
    var isPlaceholder: Bool = false
    var action: (() -> Void)? = nil
    
    var body: some View {
        Button(action: {
            if !isPlaceholder {
                action?()
            }
        }) {
            VStack(spacing: Theme.Spacing.sm) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(isActive ? .white : (isPlaceholder ? Theme.mutedForeground : color))
                    .frame(width: 48, height: 48)
                
                // Title and Subtitle
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(.appSemibold(size: 14))
                        .foregroundColor(isActive ? .white : (isPlaceholder ? Theme.mutedForeground : Theme.foreground))
                    
                    Text(subtitle)
                        .font(.appCaption)
                        .foregroundColor(isActive ? .white.opacity(0.8) : (isPlaceholder ? Theme.mutedForeground.opacity(0.7) : Theme.mutedForeground))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140) // aspect-[1.2] equivalent
            .padding(Theme.Spacing.base)
            .background(
                Group {
                    if isActive {
                        // Gradient background for active state (matching React: from-[#1ABC9C] to-[#16A085])
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Theme.primary,
                                Color(hex: "16A085")
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        Theme.cardBackground
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(
                        isActive ? Color.clear : Theme.border,
                        lineWidth: 1
                    )
            )
            .cornerRadius(Theme.Radius.card)
            .shadow(color: Theme.Shadow.medium, radius: 8, x: 0, y: 4) // shadow-lg equivalent
        }
        .buttonStyle(TrainingHubCardButtonStyle(isPlaceholder: isPlaceholder, isActive: isActive))
        .disabled(isPlaceholder)
    }
}

// MARK: - Custom Button Style
struct TrainingHubCardButtonStyle: ButtonStyle {
    let isPlaceholder: Bool
    let isActive: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(
                isPlaceholder ? 0.5 : (isActive ? (configuration.isPressed ? 0.9 : 1.0) : (configuration.isPressed ? 0.8 : 1.0))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Resource List Item Component
struct ResourceListItem: View {
    let icon: String
    let title: String
    let subtitle: String
    let iconColor: Color
    var isPlaceholder: Bool = false
    
    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(isPlaceholder ? Theme.mutedForeground : iconColor)
                .frame(width: 40, height: 40)
                .background(
                    (isPlaceholder ? Theme.mutedForeground : iconColor).opacity(0.1)
                )
                .clipShape(Circle())
            
            // Text Content
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(.appSemibold(size: 16))
                    .foregroundColor(isPlaceholder ? Theme.mutedForeground : Theme.foreground)
                
                Text(subtitle)
                    .font(.appCaption)
                    .foregroundColor(Theme.mutedForeground)
            }
            
            Spacer()
            
            // Chevron or Placeholder Badge
            if isPlaceholder {
                HStack(spacing: Theme.Spacing.xs) {
                    Text("即将推出")
                        .font(.appSmall)
                        .foregroundColor(Theme.mutedForeground)
                    Image(systemName: "clock")
                        .font(.appSmall)
                        .foregroundColor(Theme.mutedForeground)
                }
            } else {
                Image(systemName: "chevron.right")
                    .font(.appCaption)
                    .foregroundColor(Theme.mutedForeground)
            }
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

// MARK: - Template Card Component

/// 模板卡片组件
struct TemplateCard: View {
    let template: WorkoutTemplate
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                // Template Icon
                Image(systemName: "list.bullet.rectangle")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 48, height: 48)
                    .background(Theme.primary.opacity(0.15))
                    .cornerRadius(Theme.Radius.small)
                
                // Template Name
                Text(template.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Template Description (if available)
                if let description = template.templateDescription, !description.isEmpty {
                    Text(description)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.mutedForeground)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                
                // Exercise Count
                if let items = template.items, !items.isEmpty {
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "figure.strengthtraining.traditional")
                            .font(.system(size: 10))
                        Text("\(items.count) 个运动")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(Theme.mutedForeground)
                }
                
                Spacer()
            }
            .padding(Theme.Spacing.base)
            .frame(width: 160, height: 180)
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
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    TrainingHubView()
        .environment(AuthViewModel())
}
