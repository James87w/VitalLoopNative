//
//  FilterOptionItem.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Filter Option Item - 用于快照策略
//  ✅ 普通 Swift 结构体，不依赖 SwiftData，避免数据库锁定时的延迟

import Foundation

/// 过滤器选项项 - 用于快照策略
/// ✅ 普通 Swift 结构体，不依赖 SwiftData，避免数据库锁定时的延迟
/// 这个结构体用于将 SwiftData 模型转换为纯 Swift 数据，存储在内存中
/// 即使同步操作正在锁定数据库，UI 也能立即渲染过滤器选项
/// ✅ 符合 Sendable 协议，可以在 Actor 之间安全传递
/// ✅ 完全非隔离（nonisolated），可以在后台线程创建，无需跳转到主线程
struct FilterOptionItem: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    
    /// 初始化方法
    /// ✅ 显式标记为 nonisolated，确保可以在后台线程创建，不会跳转到主线程
    nonisolated init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}

