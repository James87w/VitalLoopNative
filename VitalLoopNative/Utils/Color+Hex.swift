//
//  Color+Hex.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI

// MARK: - Double Extension for Clamping
extension Comparable {
    /// 将值限制在指定范围内
    func clamped(to range: ClosedRange<Self>) -> Self {
        return min(max(self, range.lowerBound), range.upperBound)
    }
}

extension Color {
    /// 从 Hex 字符串初始化颜色
    /// - Parameter hex: Hex 字符串，支持格式: "#RRGGBB", "RRGGBB", "#RRGGBBAA", "RRGGBBAA"
    /// - Returns: Color 对象，如果解析失败则返回黑色
    /// ✅ FIXED: 确保所有 RGB 值都严格归一化到 0.0-1.0 范围，防止 UIColor 范围错误
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 4: // ARGB (16-bit)
            (a, r, g, b) = ((int >> 12) * 17, (int >> 8 & 0xF) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        // ✅ CRITICAL FIX: 确保所有值都严格归一化到 0.0-1.0 范围
        // 步骤 1: 将 UInt64 转换为 Double（值范围：0-255）
        // 步骤 2: 先 clamped 到 0.0...255.0（防御性检查）
        // 步骤 3: 除以 255.0 归一化到 0.0-1.0
        // 步骤 4: 再次 clamped 到 0.0...1.0（双重保护）
        let rDouble = Double(r)
        let gDouble = Double(g)
        let bDouble = Double(b)
        let aDouble = Double(a)
        
        // ✅ 确保除以 255.0 发生在 clamped 之后，保证值在 0.0-1.0 范围内
        let normalizedR = (rDouble.clamped(to: 0.0...255.0) / 255.0).clamped(to: 0.0...1.0)
        let normalizedG = (gDouble.clamped(to: 0.0...255.0) / 255.0).clamped(to: 0.0...1.0)
        let normalizedB = (bDouble.clamped(to: 0.0...255.0) / 255.0).clamped(to: 0.0...1.0)
        let normalizedA = (aDouble.clamped(to: 0.0...255.0) / 255.0).clamped(to: 0.0...1.0)
        
        // ✅ 最终验证：所有值必须在 0.0-1.0 范围内
        // 如果任何值超出范围，使用默认值（黑色，完全不透明）
        let finalR = normalizedR.isFinite ? normalizedR : 0.0
        let finalG = normalizedG.isFinite ? normalizedG : 0.0
        let finalB = normalizedB.isFinite ? normalizedB : 0.0
        let finalA = normalizedA.isFinite ? normalizedA : 1.0
        
        self.init(
            .sRGB,
            red: finalR.clamped(to: 0.0...1.0),
            green: finalG.clamped(to: 0.0...1.0),
            blue: finalB.clamped(to: 0.0...1.0),
            opacity: finalA.clamped(to: 0.0...1.0)
        )
    }
    
    /// 从 HSL 值初始化颜色
    /// - Parameters:
    ///   - h: 色相 (0-360)
    ///   - s: 饱和度 (0-100)
    ///   - l: 亮度 (0-100)
    ///   - alpha: 透明度 (0-1)，默认 1.0
    init(h: Double, s: Double, l: Double, alpha: Double = 1.0) {
        let h = h / 360.0
        let s = s / 100.0
        let l = l / 100.0
        
        let c = (1 - abs(2 * l - 1)) * s
        let x = c * (1 - abs((h * 6).truncatingRemainder(dividingBy: 2) - 1))
        let m = l - c / 2
        
        var r: Double = 0
        var g: Double = 0
        var b: Double = 0
        
        if h < 1.0/6.0 {
            r = c; g = x; b = 0
        } else if h < 2.0/6.0 {
            r = x; g = c; b = 0
        } else if h < 3.0/6.0 {
            r = 0; g = c; b = x
        } else if h < 4.0/6.0 {
            r = 0; g = x; b = c
        } else if h < 5.0/6.0 {
            r = x; g = 0; b = c
        } else {
            r = c; g = 0; b = x
        }
        
        // 确保所有值都在 0.0-1.0 范围内，使用 clamped 防止 UIColor 范围错误
        let normalizedR = (r + m).clamped(to: 0.0...1.0)
        let normalizedG = (g + m).clamped(to: 0.0...1.0)
        let normalizedB = (b + m).clamped(to: 0.0...1.0)
        let normalizedAlpha = alpha.clamped(to: 0.0...1.0)
        
        self.init(
            .sRGB,
            red: normalizedR,
            green: normalizedG,
            blue: normalizedB,
            opacity: normalizedAlpha
        )
    }
}

