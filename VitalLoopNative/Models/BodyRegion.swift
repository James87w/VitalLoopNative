//
//  BodyRegion.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Schema Verified: body_regions table from "VitalLoop SupaBase DB Schema.sql" (line 26-32)

import Foundation
import SwiftData

/// Body Region Model - 身体区域模型
/// Schema Reference: body_regions table (line 26-32 in "VitalLoop SupaBase DB Schema.sql")
@Model
final class BodyRegion {
    @Attribute(.unique) var id: Int // Schema: id (integer, PRIMARY KEY)
    var name: String // Schema: name (text NOT NULL UNIQUE)
    var nameZh: String? // Schema: name_zh (text, optional)
    var createdAt: Date? // Schema: created_at (timestamp with time zone, optional)
    
    init(
        id: Int,
        name: String,
        nameZh: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.nameZh = nameZh
        self.createdAt = createdAt
    }
}

