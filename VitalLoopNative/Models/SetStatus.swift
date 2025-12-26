//
//  SetStatus.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Set Status Enum - 组状态枚举
//  ✅ 定义训练组的不同状态：待完成、已完成、失败

import SwiftUI

/// 组状态枚举
/// ✅ 定义训练组的不同状态，用于 UI 显示和逻辑判断
enum SetStatus: String, Codable, Hashable {
    case pending = "pending"      // 待完成（空圆圈）
    case completed = "completed"  // 已完成（绿色对勾）
    case failed = "failed"        // 失败（红色 X）
    
    /// 显示图标名称
    var iconName: String {
        switch self {
        case .pending: return "circle"
        case .completed: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        }
    }
    
    /// 颜色标识
    var color: Color {
        switch self {
        case .pending: return Theme.mutedForeground.opacity(0.4)
        case .completed: return Theme.success
        case .failed: return Color(hex: "FF3B30") // 红色
        }
    }
    
    /// 从布尔值创建（向后兼容）
    init(from isCompleted: Bool) {
        self = isCompleted ? .completed : .pending
    }
    
    /// 转换为布尔值（向后兼容）
    var isCompleted: Bool {
        self == .completed
    }
    
    /// 默认状态
    static var `default`: SetStatus { .pending }
}

