//
//  SyncManager.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ SyncManager (Compiler Fixes)
//  1. 修复 WorkoutItem 初始化顺序: weight 必须在 createdAt 之前
//  2. 修复 Exercise 初始化: 补全 categoryId 等默认参数
//  3. 修复 Sync 逻辑中的语法错误

import Foundation
import SwiftData
import Supabase

// MARK: - Helper: Any Codable JSON
enum JSONValue: Codable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case object([String: JSONValue])
    case array([JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let v = try? container.decode(String.self) { self = .string(v) }
        else if let v = try? container.decode(Int.self) { self = .int(v) }
        else if let v = try? container.decode(Double.self) { self = .double(v) }
        else if let v = try? container.decode(Bool.self) { self = .bool(v) }
        else if let v = try? container.decode([String: JSONValue].self) { self = .object(v) }
        else if let v = try? container.decode([JSONValue].self) { self = .array(v) }
        else { throw DecodingError.typeMismatch(JSONValue.self, DecodingError.Context(codingPath: container.codingPath, debugDescription: "Unknown JSON type")) }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .int(let v): try container.encode(v)
        case .double(let v): try container.encode(v)
        case .bool(let v): try container.encode(v)
        case .object(let v): try container.encode(v)
        case .array(let v): try container.encode(v)
        case .null: try container.encodeNil()
        }
    }
}

// MARK: - DTOs (Data Transfer Objects)

// 1. 基础元数据 (ID: Int)
struct SyncMetadataIntDTO: Codable {
    let id: Int
    let name: String
    let name_zh: String?
    enum CodingKeys: String, CodingKey { case id, name, name_zh }
}

// 2. 运动类别
struct SyncCategoryDTO: Codable {
    let id: Int
    let name: String
    enum CodingKeys: String, CodingKey { case id, name }
}

// 3. 动作库
struct SyncExerciseDTO: Codable {
    let id: String
    let name: String
    enum CodingKeys: String, CodingKey { case id, name }
}

// 4. 训练记录 (Workout)
struct SyncWorkoutDTO: Codable {
    let id: String
    let user_id: String
    let name: String?
    let status: String
    let started_at: Date?
    let completed_at: Date?
    let source_template_id: String?
    
    let items: [SyncWorkoutItemDTO]?
    
    enum CodingKeys: String, CodingKey {
        case id, user_id, name, status, started_at, completed_at, source_template_id
        case items = "workout_items"
    }
}

// 5. 训练项 (WorkoutItem)
struct SyncWorkoutItemDTO: Codable {
    let id: String
    let workout_id: String
    let exercise_id: String
    let created_at: Date?
    
    let weight: Double?
    let reps: Int?
    let distance: Int? // Int
    let duration: Int?
    let rest_time: Int?
    let set_type_id: Int?
    let completion: Int?
    
    let logs: JSONValue?
    
    enum CodingKeys: String, CodingKey {
        case id, workout_id, exercise_id, created_at, weight, reps, distance, duration, rest_time, set_type_id, completion, logs
    }
}

// 6. 模板 (Template)
struct SyncWorkoutTemplateDTO: Codable {
    let id: String
    let user_id: String
    let name: String
    let description: String?
    let is_public: Bool
    let status: String
    let created_at: Date
    let updated_at: Date
    
    let items: [SyncWorkoutTemplateItemDTO]?
    
    enum CodingKeys: String, CodingKey {
        case id, user_id, name, description, is_public, status, created_at, updated_at
        case items = "workout_template_items"
    }
}

// 7. 模板项 (Template Item)
struct SyncWorkoutTemplateItemDTO: Codable {
    let id: String
    let template_id: String
    let exercise_id: String
    let order_index: Int
    
    let target_reps: Int?
    let target_weight: Double?
    let target_distance: Int? // Int
    let target_duration: Int?
    
    let rest_time: Int?
    let set_type_id: Int?
    let notes: String?
    
    let created_at: Date
    let updated_at: Date
    
    enum CodingKeys: String, CodingKey {
        case id, template_id, exercise_id, order_index, target_reps, target_weight, target_distance, target_duration, rest_time, set_type_id, notes, created_at, updated_at
    }
}

// MARK: - SyncManager Implementation

final class SyncManager {
    static let shared = SyncManager()
    
    var modelContainer: ModelContainer?
    
    private init() {}
    
    private var supabase: SupabaseClient? {
        return SupabaseManager.shared.client
    }
    
    // MARK: - Public API
    
    func syncPublicMetadata() async {
        guard let container = modelContainer, let client = supabase else { return }
        print("🌍 Syncing public metadata (Flat Architecture)...")
        
        let context = ModelContext(container)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        await syncBodyRegions(client: client, context: context, decoder: decoder)
        await syncMuscleGroups(client: client, context: context, decoder: decoder)
        await syncEquipment(client: client, context: context, decoder: decoder)
        await syncSetTypes(client: client, context: context, decoder: decoder)
        await syncCategories(client: client, context: context, decoder: decoder)
        await syncExercises(client: client, context: context, decoder: decoder)
        
        print("✅ All public metadata sync completed")
    }
    
    func syncUserData(userId: String) async {
        guard let container = modelContainer, let client = supabase else { return }
        print("👤 Syncing user data for: \(userId)...")
        
        let context = ModelContext(container)
        
        await syncWorkouts(userId: userId, client: client, context: context)
        await syncTemplates(userId: userId, client: client, context: context)
        
        try? context.save()
        print("✅ User data sync completed")
    }
    
    // MARK: - Internal Sync Logic (Metadata)
    
    private func syncBodyRegions(client: SupabaseClient, context: ModelContext, decoder: JSONDecoder) async {
        do {
            print("   ↳ Fetching body_regions...")
            let response = try await client.from("body_regions").select().execute()
            let items = try decoder.decode([SyncMetadataIntDTO].self, from: response.data)
            
            for dto in items {
                let id = dto.id
                let predicate = #Predicate<BodyRegion> { $0.id == id }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.name = dto.name
                    existing.nameZh = dto.name_zh
                } else {
                    let newObj = BodyRegion(id: id, name: dto.name, nameZh: dto.name_zh)
                    context.insert(newObj)
                }
            }
            try context.save()
        } catch { print("   ❌ Sync body_regions failed: \(error)") }
    }
    
    private func syncMuscleGroups(client: SupabaseClient, context: ModelContext, decoder: JSONDecoder) async {
        do {
            print("   ↳ Fetching muscle_groups...")
            let response = try await client.from("muscle_groups").select().execute()
            let items = try decoder.decode([SyncMetadataIntDTO].self, from: response.data)
            
            for dto in items {
                let id = dto.id
                let predicate = #Predicate<MuscleGroup> { $0.id == id }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.name = dto.name
                    existing.nameZh = dto.name_zh
                } else {
                    let newObj = MuscleGroup(id: id, name: dto.name, nameZh: dto.name_zh)
                    context.insert(newObj)
                }
            }
            try context.save()
        } catch { print("   ❌ Sync muscle_groups failed: \(error)") }
    }
    
    private func syncEquipment(client: SupabaseClient, context: ModelContext, decoder: JSONDecoder) async {
        do {
            print("   ↳ Fetching equipment...")
            let response = try await client.from("equipment").select().execute()
            let items = try decoder.decode([SyncMetadataIntDTO].self, from: response.data)
            
            for dto in items {
                let id = dto.id
                let predicate = #Predicate<Equipment> { $0.id == id }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.name = dto.name
                    existing.nameZh = dto.name_zh
                } else {
                    let newObj = Equipment(id: id, name: dto.name, nameZh: dto.name_zh)
                    context.insert(newObj)
                }
            }
            try context.save()
        } catch { print("   ❌ Sync equipment failed: \(error)") }
    }
    
    private func syncSetTypes(client: SupabaseClient, context: ModelContext, decoder: JSONDecoder) async {
        do {
            print("   ↳ Fetching worktout_set_type...")
            let response = try await client.from("worktout_set_type").select().execute()
            let items = try decoder.decode([SyncMetadataIntDTO].self, from: response.data)
            
            for dto in items {
                let id = dto.id
                let predicate = #Predicate<WorkoutSetType> { $0.id == id }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.name = dto.name
                    existing.nameZh = dto.name_zh
                } else {
                    let newObj = WorkoutSetType(id: id, name: dto.name, nameZh: dto.name_zh)
                    context.insert(newObj)
                }
            }
            try context.save()
        } catch { print("   ❌ Sync set_types failed: \(error)") }
    }
    
    private func syncCategories(client: SupabaseClient, context: ModelContext, decoder: JSONDecoder) async {
        do {
            print("   ↳ Fetching exercise_categories...")
            let response = try await client.from("exercise_categories").select().execute()
            let items = try decoder.decode([SyncCategoryDTO].self, from: response.data)
            
            for dto in items {
                let id = dto.id
                let predicate = #Predicate<ExerciseCategoryModel> { $0.id == id }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.name = dto.name
                } else {
                    let newObj = ExerciseCategoryModel(id: id, name: dto.name)
                    context.insert(newObj)
                }
            }
            try context.save()
        } catch { print("   ❌ Sync categories failed: \(error)") }
    }
    
    private func syncExercises(client: SupabaseClient, context: ModelContext, decoder: JSONDecoder) async {
        do {
            print("   ↳ Fetching exercise_library...")
            let response = try await client.from("exercise_library").select().execute()
            let items = try decoder.decode([SyncExerciseDTO].self, from: response.data)
            print("   📥 Downloaded \(items.count) exercises")
            
            for dto in items {
                let id = dto.id
                let predicate = #Predicate<Exercise> { $0.id == id }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                if let existing = try? context.fetch(descriptor).first {
                    existing.name = dto.name
                } else {
                    // ✅ 修复：提供 categoryId 等默认参数，避免 Missing arguments 报错
                    let newObj = Exercise(
                        id: id,
                        name: dto.name,
                        categoryId: 0,
                        weightMechanic: "isolation",
                        targetMuscleIds: [],
                        equipmentIds: []
                    )
                    context.insert(newObj)
                }
            }
            try context.save()
        } catch { print("   ❌ Sync exercises failed: \(error)") }
    }
    
    // MARK: - Internal Sync Logic (User Data)
    
    private func syncWorkouts(userId: String, client: SupabaseClient, context: ModelContext) async {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            print("   ↳ Fetching workouts & flattened items...")
            let response = try await client
                .from("workouts")
                .select("*, workout_items(*)")
                .eq("user_id", value: userId)
                .order("started_at", ascending: false)
                .execute()
            
            let workouts = try decoder.decode([SyncWorkoutDTO].self, from: response.data)
            print("   📥 Downloaded \(workouts.count) workouts")
            
            for dto in workouts {
                let workoutId = dto.id
                let predicate = #Predicate<Workout> { $0.id == workoutId }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                let workout: Workout
                if let existing = try? context.fetch(descriptor).first {
                    workout = existing
                    workout.status = dto.status
                    workout.completedAt = dto.completed_at
                    workout.sourceTemplateId = dto.source_template_id
                } else {
                    workout = Workout(
                        id: dto.id,
                        userId: dto.user_id,
                        name: dto.name ?? "训练",
                        status: dto.status,
                        startedAt: dto.started_at ?? Date(),
                        sourceTemplateId: dto.source_template_id
                    )
                    context.insert(workout)
                }
                
                // 处理扁平化的 Items (Sets)
                if let itemDTOs = dto.items {
                    let existingItems = workout.items ?? []
                    var existingItemMap = Dictionary(uniqueKeysWithValues: existingItems.map { ($0.id, $0) })
                    
                    for itemDto in itemDTOs {
                        if let existingItem = existingItemMap[itemDto.id] {
                            // Update existing set
                            existingItem.weight = itemDto.weight
                            existingItem.reps = itemDto.reps
                            existingItem.distance = itemDto.distance // Int
                            existingItem.duration = itemDto.duration
                            existingItem.restTime = itemDto.rest_time
                            existingItem.setTypeId = itemDto.set_type_id
                            existingItem.completion = itemDto.completion ?? 0
                            
                            existingItemMap.removeValue(forKey: itemDto.id)
                        } else {
                            // Create new set
                            // ✅ 修复：参数顺序调整 (weight 必须在 createdAt 之前)
                            let newItem = WorkoutItem(
                                id: itemDto.id,
                                exerciseId: itemDto.exercise_id,
                                // 业务数据放在前面
                                weight: itemDto.weight,
                                reps: itemDto.reps,
                                distance: itemDto.distance,
                                duration: itemDto.duration,
                                restTime: itemDto.rest_time,
                                setTypeId: itemDto.set_type_id,
                                completion: itemDto.completion ?? 0,
                                // createdAt 放在最后
                                createdAt: itemDto.created_at ?? Date()
                            )
                            newItem.workout = workout
                            context.insert(newItem)
                        }
                    }
                }
            }
        } catch {
            print("   ❌ Sync workouts failed: \(error)")
        }
    }
    
    private func syncTemplates(userId: String, client: SupabaseClient, context: ModelContext) async {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            print("   ↳ Fetching templates & flattened items...")
            let response = try await client
                .from("workout_templates")
                .select("*, workout_template_items(*)")
                .eq("user_id", value: userId)
                .order("created_at", ascending: false)
                .execute()
            
            let templates = try decoder.decode([SyncWorkoutTemplateDTO].self, from: response.data)
            print("   📥 Downloaded \(templates.count) templates")
            
            for dto in templates {
                let templateId = dto.id
                let predicate = #Predicate<WorkoutTemplate> { $0.id == templateId }
                let descriptor = FetchDescriptor(predicate: predicate)
                
                let template: WorkoutTemplate
                if let existing = try? context.fetch(descriptor).first {
                    template = existing
                    template.name = dto.name
                    template.desc = dto.description
                    template.isPublic = dto.is_public
                    template.status = dto.status
                    template.updatedAt = dto.updated_at
                } else {
                    template = WorkoutTemplate(
                        id: dto.id,
                        userId: dto.user_id,
                        name: dto.name,
                        desc: dto.description,
                        isPublic: dto.is_public,
                        status: dto.status,
                        createdAt: dto.created_at,
                        updatedAt: dto.updated_at
                    )
                    context.insert(template)
                }
                
                if let itemDTOs = dto.items {
                    let existingItems = template.items ?? []
                    var existingItemMap = Dictionary(uniqueKeysWithValues: existingItems.map { ($0.id, $0) })
                    
                    for itemDto in itemDTOs {
                        if let existingItem = existingItemMap[itemDto.id] {
                            // Update
                            existingItem.orderIndex = itemDto.order_index
                            existingItem.targetReps = itemDto.target_reps
                            existingItem.targetWeight = itemDto.target_weight
                            existingItem.targetDistance = itemDto.target_distance // Int
                            existingItem.targetDuration = itemDto.target_duration
                            existingItem.restTime = itemDto.rest_time
                            existingItem.setTypeId = itemDto.set_type_id
                            existingItem.notes = itemDto.notes
                            existingItem.updatedAt = itemDto.updated_at
                            
                            existingItemMap.removeValue(forKey: itemDto.id)
                        } else {
                            // Create
                            let newItem = WorkoutTemplateItem(
                                id: itemDto.id,
                                exerciseId: itemDto.exercise_id,
                                orderIndex: itemDto.order_index,
                                targetReps: itemDto.target_reps,
                                targetWeight: itemDto.target_weight,
                                targetDistance: itemDto.target_distance, // Int
                                targetDuration: itemDto.target_duration,
                                restTime: itemDto.rest_time,
                                setTypeId: itemDto.set_type_id,
                                notes: itemDto.notes,
                                createdAt: itemDto.created_at,
                                updatedAt: itemDto.updated_at
                            )
                            newItem.template = template
                            context.insert(newItem)
                        }
                    }
                }
            }
        } catch { print("   ❌ Sync templates failed: \(error)") }
    }
}