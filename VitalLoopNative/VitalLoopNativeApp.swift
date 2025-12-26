//
//  VitalLoopNativeApp.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ App Entry Point (Dependency Injection Root)
//  1. 初始化 ModelContainer
//  2. 初始化 DatabaseActor
//  3. 初始化并注入 WorkoutSessionManager

import SwiftUI
import SwiftData

@main
struct VitalLoopNativeApp: App {
    let container: ModelContainer
    let databaseActor: DatabaseActor
    let workoutSessionManager: WorkoutSessionManager
    
    init() {
        do {
            // 1. 创建 ModelContainer
            let schema = Schema([
                Workout.self,
                WorkoutItem.self,
                WorkoutTemplate.self,
                WorkoutTemplateItem.self,
                Exercise.self,
                BodyRegion.self,
                MuscleGroup.self,
                Equipment.self,
                WorkoutSetType.self,
                ExerciseCategoryModel.self,
                UserProfile.self // 如果有
            ])
            
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // 2. 创建 DatabaseActor (单例或共享实例)
            databaseActor = DatabaseActor(modelContainer: container)
            
            // 3. 创建 WorkoutSessionManager (注入依赖)
            // 注意：这里使用 mainContext，但在 Actor 内部会用它自己的 context
            workoutSessionManager = WorkoutSessionManager(
                modelContext: container.mainContext,
                databaseActor: databaseActor
            )
            
            // 配置 SyncManager
            SyncManager.shared.modelContainer = container
            
        } catch {
            fatalError("Failed to configure SwiftData container: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                // ✅ 注入 SwiftData 上下文
                .modelContainer(container)
                // ✅ 注入 iOS 17 @Observable Manager
                .environment(workoutSessionManager)
                // ✅ 注入 Actor (如果 View 直接需要)
                // .environment(databaseActor) 
        }
    }
}