//
//  SyncMetadata.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import Foundation
import SwiftData

/// 同步元数据，用于存储最后同步时间戳
/// ✅ Schema Verified: 使用实际表名作为 entityType
@Model
final class SyncMetadata {
    @Attribute(.unique) var entityType: String // 例如: "exercise_library", "workouts" (匹配实际表名)
    var lastSyncAt: Date
    
    init(entityType: String, lastSyncAt: Date = Date.distantPast) {
        self.entityType = entityType
        self.lastSyncAt = lastSyncAt
    }
}

