//
//  Theme+Examples.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  此文件包含设计系统的使用示例
//  在实际项目中，你可以删除此文件或将其作为参考

import SwiftUI

// MARK: - 使用示例

struct ThemeExamplesView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                // 颜色示例
                colorExamples
                
                // 字体示例
                typographyExamples
                
                // 间距和圆角示例
                spacingExamples
            }
            .padding()
            .background(Theme.background)
        }
    }
    
    // MARK: - 颜色示例
    private var colorExamples: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("颜色系统")
                .appHeadlineStyle()
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.md) {
                ColorCard(title: "Primary", color: Theme.primary)
                ColorCard(title: "Secondary", color: Theme.secondary)
                ColorCard(title: "Success", color: Theme.success)
                ColorCard(title: "Destructive", color: Theme.destructive)
                ColorCard(title: "Warning", color: Theme.warning)
                ColorCard(title: "Accent", color: Theme.accent)
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
    }
    
    // MARK: - 字体示例
    private var typographyExamples: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("字体系统")
                .appHeadlineStyle()
            
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("标题 (appTitle)")
                    .appTitleStyle()
                
                Text("大标题 (appLargeTitle)")
                    .appLargeTitleStyle()
                
                Text("标题 (appHeadline)")
                    .appHeadlineStyle()
                
                Text("正文 (appBody)")
                    .appBodyStyle()
                
                Text("次要文字 (appMuted)")
                    .appMutedStyle()
                
                Text("1234.56")
                    .appMonoStyle()
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
    }
    
    // MARK: - 间距和圆角示例
    private var spacingExamples: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("间距和圆角")
                .appHeadlineStyle()
            
            VStack(spacing: Theme.Spacing.md) {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .fill(Theme.cardBackground)
                    .frame(height: 60)
                    .overlay(
                        Text("卡片圆角 (12px)")
                            .appBodyStyle()
                    )
                
                Button(action: {}) {
                    Text("按钮圆角 (6px)")
                        .appBodyStyle()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.primary)
                        .foregroundColor(.white)
                        .cornerRadius(Theme.Radius.button)
                }
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
    }
}

// MARK: - 辅助视图
struct ColorCard: View {
    let title: String
    let color: Color
    
    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: Theme.Radius.small)
                .fill(color)
                .frame(height: 60)
            
            Text(title)
                .font(.appCaption)
                .foregroundColor(Theme.foreground)
        }
    }
}

#Preview {
    ThemeExamplesView()
}

