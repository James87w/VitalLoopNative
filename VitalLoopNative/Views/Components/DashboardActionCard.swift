//
//  DashboardActionCard.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Dashboard Action Card - 仪表板操作卡片
//  ✅ 可重用的标准卡片组件，支持标题和副标题，统一 HomeHub 和 TrainingHub 的样式

import SwiftUI

/// 仪表板操作卡片组件
/// ✅ iOS 26 风格：统一的卡片样式，支持标题和副标题
struct DashboardActionCard: View {
    // MARK: - Properties
    
    let title: String
    let subtitle: String?
    let icon: String
    let iconColor: Color
    var backgroundColor: Color? = nil
    var backgroundMaterial: Material? = nil
    var isPlaceholder: Bool = false
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(isPlaceholder ? Theme.mutedForeground : iconColor)
            
            // Title
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(isPlaceholder ? Theme.mutedForeground : Theme.foreground)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            
            // Subtitle (if provided)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120) // ✅ 与 HomeHub Quick Actions 保持一致的高度
        .padding(Theme.Spacing.base)
        .background(
            Group {
                if let material = backgroundMaterial {
                    // ✅ iOS 26 风格：玻璃态效果
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .fill(material)
                } else if let bgColor = backgroundColor {
                    // ✅ 自定义背景色
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .fill(bgColor)
                } else {
                    // ✅ 默认：卡片背景
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .fill(Theme.cardBackground)
                }
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(Theme.border, lineWidth: 1)
        )
        .opacity(isPlaceholder ? 0.6 : 1.0)
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        HStack(spacing: Theme.Spacing.md) {
            DashboardActionCard(
                title: "动作库",
                subtitle: "浏览全部",
                icon: "book.closed.fill",
                iconColor: Theme.primary
            )
            
            DashboardActionCard(
                title: "开始自由训练",
                subtitle: "快速开始",
                icon: "play.circle.fill",
                iconColor: Theme.primary,
                backgroundColor: Theme.primary.opacity(0.1)
            )
        }
        
        HStack(spacing: Theme.Spacing.md) {
            DashboardActionCard(
                title: "我的模板",
                subtitle: "自定义计划",
                icon: "list.bullet.rectangle",
                iconColor: Theme.primary,
                backgroundMaterial: .ultraThinMaterial
            )
            
            DashboardActionCard(
                title: "占位符",
                subtitle: nil,
                icon: "questionmark",
                iconColor: Theme.secondary,
                isPlaceholder: true
            )
        }
    }
    .padding()
    .background(Theme.background)
}

