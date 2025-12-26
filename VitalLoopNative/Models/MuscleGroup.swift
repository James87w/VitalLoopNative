//
//  MuscleGroup.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Schema Verified: muscle_groups table from direct database query
//  Columns: id (integer), name (text), deleted_at (timestamp), region_id (integer), name_zh (text)

import Foundation
import SwiftData

/// Muscle Group Model - 肌肉组模型
/// Schema Reference: muscle_groups table (verified via direct DB query)
@Model
final class MuscleGroup {
    @Attribute(.unique) var id: Int // Schema: id (integer, PRIMARY KEY)
    var name: String // Schema: name (text NOT NULL UNIQUE)
    var nameZh: String? // Schema: name_zh (text, optional)
    var regionId: Int? // Schema: region_id (integer, nullable) - FK to body_regions
    var deletedAt: Date? // Schema: deleted_at (timestamp with time zone, nullable)
    
    init(
        id: Int,
        name: String,
        nameZh: String? = nil,
        regionId: Int? = nil,
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.nameZh = nameZh
        self.regionId = regionId
        self.deletedAt = deletedAt
    }
    
    /// 获取显示名称（优先使用中文名称）
    var displayName: String {
        return nameZh ?? name
    }
}

