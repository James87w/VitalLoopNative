//
//  SetType.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Set Type Enum - 组类型枚举
//  ✅ 定义训练组的不同类型及其颜色标识

import SwiftUI

/// 组类型枚举
/// ✅ 定义训练组的不同类型，用于区分热身、正常、递减、力竭、AMRAP 等
enum SetType: String, Codable, Hashable, CaseIterable {
    case warmup = "warmup"      // 热身组（橙色）
    case normal = "normal"      // 正常组（主色）
    case drop = "drop"          // 递减组（蓝色）
    case failure = "failure"    // 力竭组（红色）
    case amrap = "amrap"        // AMRAP（金色）
    
    /// 显示名称
    var displayName: String {
        switch self {
        case .warmup: return "热身"
        case .normal: return "正常"
        case .drop: return "递减"
        case .failure: return "力竭"
        case .amrap: return "AMRAP"
        }
    }
    
    /// 颜色标识
    var color: Color {
        switch self {
        case .warmup: return Color(hex: "FF9500") // 橙色
        case .normal: return Theme.primary         // 主色
        case .drop: return Color(hex: "007AFF")    // 蓝色
        case .failure: return Color(hex: "FF3B30") // 红色
        case .amrap: return Color(hex: "FFD700")   // 金色
        }
    }
    
    /// 从字符串创建（用于兼容旧数据）
    /// ✅ nonisolated 以支持在非主 actor 上下文中使用
    nonisolated init?(from string: String) {
        let lowercased = string.lowercased()
        switch lowercased {
        case "warmup", "warm-up", "warm_up": self = .warmup
        case "normal", "regular", "": self = .normal
        case "drop", "drop-set", "drop_set": self = .drop
        case "failure", "to-failure", "to_failure": self = .failure
        case "amrap", "as-many-reps-as-possible": self = .amrap
        default: return nil
        }
    }
    
    /// 默认类型
    static var `default`: SetType { .normal }
}

