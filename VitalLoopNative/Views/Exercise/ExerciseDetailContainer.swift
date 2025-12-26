//
//  ExerciseDetailContainer.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI
import SwiftData

/// Exercise Detail Container - 基于 ID 的导航容器
/// ✅ FIXED: 使用稳定的 String ID 而不是易变的对象引用，防止导航弹出返回
/// 这个容器接收 exerciseId，然后使用 SwiftData Query 查找对应的 Exercise 对象
struct ExerciseDetailContainer: View {
    let exerciseId: String
    @Query private var exercises: [Exercise]
    
    init(exerciseId: String) {
        self.exerciseId = exerciseId
        // 创建谓词来查找特定 ID 的 Exercise
        let id = exerciseId
        _exercises = Query(filter: #Predicate<Exercise> { $0.id == id })
    }
    
    var body: some View {
        if let exercise = exercises.first {
            ExerciseDetailView(exercise: exercise)
        } else {
            // 回退视图：如果找不到 Exercise，显示错误信息
            ContentUnavailableView(
                "Exercise Not Found",
                systemImage: "exclamationmark.triangle",
                description: Text("The exercise with ID '\(exerciseId)' could not be found.")
            )
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

