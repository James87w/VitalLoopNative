//
//  Typography.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI

/// 字体系统扩展
/// 映射 React 项目的字体样式到 SwiftUI
extension Font {
    /// 应用标题字体（对应 React: text-2xl font-bold）
    static var appTitle: Font {
        .system(size: 24, weight: .bold, design: .default)
    }
    
    /// 应用大标题字体（对应 React: text-xl font-bold）
    static var appLargeTitle: Font {
        .system(size: 20, weight: .bold, design: .default)
    }
    
    /// 应用标题字体（对应 React: text-lg font-semibold）
    static var appHeadline: Font {
        .system(size: 18, weight: .semibold, design: .default)
    }
    
    /// 应用正文字体（对应 React: text-base）
    static var appBody: Font {
        .system(size: 16, weight: .regular, design: .default)
    }
    
    /// 应用小字体（对应 React: text-sm）
    static var appCaption: Font {
        .system(size: 14, weight: .regular, design: .default)
    }
    
    /// 应用超小字体（对应 React: text-xs）
    static var appSmall: Font {
        .system(size: 12, weight: .regular, design: .default)
    }
    
    /// 等宽字体（用于数字/数据，对应 React: font-mono）
    static func appMono(size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
    
    /// 中等字重（对应 React: font-medium）
    static func appMedium(size: CGFloat = 16) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
    
    /// 半粗体（对应 React: font-semibold）
    static func appSemibold(size: CGFloat = 16) -> Font {
        .system(size: size, weight: .semibold, design: .default)
    }
    
    /// 粗体（对应 React: font-bold）
    static func appBold(size: CGFloat = 16) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }
}

/// View 扩展，提供便捷的字体修饰符
extension View {
    /// 应用标题样式
    func appTitleStyle() -> some View {
        self.font(.appTitle)
            .foregroundColor(Theme.foreground)
    }
    
    /// 应用大标题样式
    func appLargeTitleStyle() -> some View {
        self.font(.appLargeTitle)
            .foregroundColor(Theme.foreground)
    }
    
    /// 应用标题样式
    func appHeadlineStyle() -> some View {
        self.font(.appHeadline)
            .foregroundColor(Theme.foreground)
    }
    
    /// 应用正文样式
    func appBodyStyle() -> some View {
        self.font(.appBody)
            .foregroundColor(Theme.foreground)
    }
    
    /// 应用次要文字样式
    func appMutedStyle() -> some View {
        self.font(.appCaption)
            .foregroundColor(Theme.mutedForeground)
    }
    
    /// 应用等宽数字样式
    func appMonoStyle(size: CGFloat = 16) -> some View {
        self.font(.appMono(size: size))
            .foregroundColor(Theme.foreground)
    }
}

