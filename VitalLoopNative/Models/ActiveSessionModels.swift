//
//  ActiveSessionModels.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-24.
//
//  ✅ Fixed: distance 类型改为 Int? (Meters)

import Foundation
import SwiftUI

enum TrackingField: String, Codable, CaseIterable, Hashable {
    case weight = "weight"
    case reps = "reps"
    case distance = "distance"
    case duration = "duration"
}

enum ExerciseParameterType: String, CaseIterable, Hashable {
    case weightReps = "weight_reps"
    case weightOnly = "weight_only"
    case repsOnly = "reps_only"
    case distanceTime = "distance_time"
    case timeOnly = "time_only"
    case distanceOnly = "distance_only"
    
    func headerLabels() -> [String] {
        let prefs = UserPreferences.shared
        switch self {
        case .weightReps: return [prefs.getUnitString(for: .weight), "Reps"]
        case .weightOnly: return [prefs.getUnitString(for: .weight)]
        case .repsOnly: return ["Reps"]
        case .distanceTime: return [prefs.getUnitString(for: .distance), "Time"]
        case .timeOnly: return ["Time"]
        case .distanceOnly: return [prefs.getUnitString(for: .distance)]
        }
    }
}

struct ActiveSet: Identifiable, Hashable {
    let id: UUID
    var weight: Double?
    var reps: Int?
    var distance: Int?     // ✅ Changed to Int
    var duration: Int?
    var restTime: Int?
    var notes: String?
    var setType: SetType
    var status: SetStatus
    
    init(
        id: UUID = UUID(),
        weight: Double? = nil,
        reps: Int? = nil,
        distance: Int? = nil, // ✅ Changed to Int
        duration: Int? = nil,
        restTime: Int? = nil,
        notes: String? = nil,
        setType: SetType = .normal,
        status: SetStatus = .pending
    ) {
        self.id = id
        self.weight = weight
        self.reps = reps
        self.distance = distance
        self.duration = duration
        self.restTime = restTime
        self.notes = notes
        self.setType = setType
        self.status = status
    }
}

struct WorkoutSetLog: Hashable, Sendable {
    let weight: Double?
    let reps: Int?
    let distance: Int?     // ✅ Changed to Int
    let duration: Int?
    let setType: SetType?
    
    nonisolated init(
        weight: Double? = nil,
        reps: Int? = nil,
        distance: Int? = nil, // ✅ Changed to Int
        duration: Int? = nil,
        setType: SetType? = nil
    ) {
        self.weight = weight
        self.reps = reps
        self.distance = distance
        self.duration = duration
        self.setType = setType
    }
}

struct UserPreferences {
    static let shared = UserPreferences()
    var unitPreference: String = "metric"
    private init() {}
    func getUnitString(for field: TrackingField) -> String {
        switch field {
        case .weight: return unitPreference == "imperial" ? "lbs" : "kg"
        case .reps: return "Reps"
        case .distance: return "m"
        case .duration: return "sec"
        }
    }
}