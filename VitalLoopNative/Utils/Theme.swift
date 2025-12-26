//
//  Theme.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI

/// 应用设计系统主题
/// 与 React 项目完全对齐的颜色、间距和字体系统
enum Theme {
    // MARK: - Colors
    
    /// 品牌主色（Primary Action Color）
    /// React: #22c55e (tailwind) 或 #1ABC9C (设计文档)
    static let primary = Color(hex: "1ABC9C")
    
    /// 品牌次色（Secondary Emphasis）
    /// React: #3b82f6 (tailwind) 或 #3498DB (设计文档)
    static let secondary = Color(hex: "3498DB")
    
    /// 主背景色（Page Root Background）
    /// React: hsl(222.2 84% 4.9%) - bg-slate-950
    static let background = Color(h: 222.2, s: 84, l: 4.9)
    
    /// 卡片/表面背景色（Card/Surface Background）
    /// React: bg-slate-900 (比背景稍亮)
    static let cardBackground = Color(h: 222.2, s: 47, l: 11)
    
    /// 前景文字色（Foreground Text）
    /// React: hsl(210 40% 98%)
    static let foreground = Color(h: 210, s: 40, l: 98)
    
    /// 次要文字色（Muted Text）
    /// React: hsl(217.2 32.6% 17.5%)
    static let muted = Color(h: 217.2, s: 32.6, l: 17.5)
    
    /// 次要文字前景色（Muted Foreground）
    /// React: hsl(215 20.2% 65.1%)
    static let mutedForeground = Color(h: 215, s: 20.2, l: 65.1)
    
    /// 强调色（Accent Color）
    /// React: hsl(217.2 32.6% 17.5%)
    static let accent = Color(h: 217.2, s: 32.6, l: 17.5)
    
    /// 强调色前景（Accent Foreground）
    /// React: hsl(210 40% 98%)
    static let accentForeground = Color(h: 210, s: 40, l: 98)
    
    /// 边框色（Border Color）
    /// React: hsl(217.2 32.6% 17.5%)
    static let border = Color(h: 217.2, s: 32.6, l: 17.5)
    
    /// 输入框背景色（Input Background）
    /// React: hsl(217.2 32.6% 17.5%)
    static let input = Color(h: 217.2, s: 32.6, l: 17.5)
    
    /// 语义颜色 - 成功（Success）
    /// React: #2ECC71
    static let success = Color(hex: "2ECC71")
    
    /// 语义颜色 - 错误/破坏性（Error/Destructive）
    /// React: #E74C3C
    static let destructive = Color(hex: "E74C3C")
    
    /// 语义颜色 - 警告（Warning）
    /// React: #F39C12
    static let warning = Color(hex: "F39C12")
    
    /// 语义颜色 - 信息（Info）
    static let info = Color(hex: "3498DB")
    
    // MARK: - Spacing
    
    /// 间距系统（匹配 Tailwind 间距）
    enum Spacing {
        static let xs: CGFloat = 4    // 0.25rem
        static let sm: CGFloat = 8    // 0.5rem
        static let md: CGFloat = 12  // 0.75rem
        static let base: CGFloat = 16 // 1rem
        static let lg: CGFloat = 20  // 1.25rem
        static let xl: CGFloat = 24  // 1.5rem
        static let xxl: CGFloat = 32 // 2rem
        static let xxxl: CGFloat = 48 // 3rem
    }
    
    // MARK: - Border Radius
    
    /// 圆角系统（匹配 React 项目）
    enum Radius {
        /// 小圆角 - rounded-sm (4px)
        static let small: CGFloat = 4
        static let sm: CGFloat = 4 // Alias for small
        
        /// 按钮/输入框圆角 - rounded-md (6px)
        static let button: CGFloat = 6
        
        /// 默认圆角 - var(--radius) (8px)
        static let `default`: CGFloat = 8
        
        /// 中等圆角 - rounded-md (12px)
        static let md: CGFloat = 12 // Standard medium radius for cards
        
        /// 卡片/容器圆角 - rounded-xl (12px)
        static let card: CGFloat = 12
        
        /// 大圆角 - rounded-lg (16px)
        static let lg: CGFloat = 16
    }
    
    // MARK: - Shadows
    
    /// 阴影系统
    enum Shadow {
        /// 小阴影（subtle shadow）
        static let small = Color.black.opacity(0.05)
        
        /// 卡片阴影（subtle shadow）
        static let card = Color.black.opacity(0.05)
        
        /// 中等阴影
        static let medium = Color.black.opacity(0.1)
        
        /// 强阴影
        static let strong = Color.black.opacity(0.2)
    }
}

/// AppColor 别名，提供更简洁的访问方式
typealias AppColor = Theme

