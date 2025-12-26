//
//  Equipment.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Schema Verified: equipment table from "VitalLoop SupaBase DB Schema.sql" (line 58-65)

import Foundation
import SwiftData

/// Equipment Model - 器械模型
/// Schema Reference: equipment table (line 58-65 in "VitalLoop SupaBase DB Schema.sql")
@Model
final class Equipment {
    @Attribute(.unique) var id: Int // Schema: id (integer, PRIMARY KEY)
    var name: String // Schema: name (text NOT NULL UNIQUE)
    var iconUrl: String? // Schema: icon_url (text, optional)
    var nameZh: String? // Schema: name_zh (text, optional)
    var createdAt: Date? // Schema: created_at (timestamp with time zone, optional)
    
    init(
        id: Int,
        name: String,
        iconUrl: String? = nil,
        nameZh: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.iconUrl = iconUrl
        self.nameZh = nameZh
        self.createdAt = createdAt
    }
}

