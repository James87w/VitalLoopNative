//
//  DataSeeder.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ DataSeeder (Fixed)
//  1. 修复 seedExercises 调用语法
//  2. 适配新的 DatabaseActor API

import Foundation
import SwiftData

class DataSeeder {
    let databaseActor: DatabaseActor
    
    init(databaseActor: DatabaseActor) {
        self.databaseActor = databaseActor
    }
    
    func seed(userId: String) async {
        // 1. 种子化动作数据
        // 注意：这里调用的是 DatabaseActor 中定义的 func seedExercises(_ exercises: ...)
        // 不需要参数标签，直接传入数组元组
        await databaseActor.seedExercises([
            (id: "bench-press", name: "Bench Press"),
            (id: "squat", name: "Squat"),
            (id: "deadlift", name: "Deadlift"),
            (id: "overhead-press", name: "Overhead Press"),
            (id: "pull-up", name: "Pull Up")
        ])
        
        // 2. 种子化示例训练 (可选)
        _ = await databaseActor.createWorkout(
            userId: userId,
            name: "My First Workout"
        )
        
        print("✅ Data seeded successfully.")
    }
}