//
//  ContentView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            ExerciseListView()
                .tabItem {
                    Label("运动库", systemImage: "dumbbell.fill")
                }
            
            // 可以添加其他标签页
            Text("训练")
                .tabItem {
                    Label("训练", systemImage: "figure.run")
                }
            
            Text("统计")
                .tabItem {
                    Label("统计", systemImage: "chart.bar.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Exercise.self, Item.self], inMemory: true)
}
