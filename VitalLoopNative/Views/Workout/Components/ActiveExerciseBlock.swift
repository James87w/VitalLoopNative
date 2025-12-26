//
//  ActiveExerciseBlock.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Active Exercise Block - Fix Phase 10
//  ✅ 适配新的 ActiveExerciseEngine 和 ActiveSet

import SwiftUI

struct ActiveExerciseBlock: View {
    @ObservedObject var engine: ActiveExerciseEngine // ✅ 使用 ObservedObject 监听变化
    var onDelete: () -> Void
    
    @FocusState private var focusedField: WorkoutFocusField?
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // Header
            HStack {
                Text(engine.exerciseName.isEmpty ? "未知运动" : engine.exerciseName)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Theme.mutedForeground.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            
            // Grid
            Grid(horizontalSpacing: 8) {
                // Headers
                GridRow {
                    Text("").frame(width: 60)
                    HStack(spacing: Theme.Spacing.sm) {
                        // 暂时使用默认标题，或者您可以从 parameterType 获取
                        let labels = ["Weight", "Reps"] 
                        ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                            Text(label)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.mutedForeground.opacity(0.6))
                            if index < labels.count - 1 { Spacer() }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text("").frame(width: 100)
                }
                
                // Rows
                ForEach(Array(engine.sets.enumerated()), id: \.element.id) { index, set in
                    GridRow {
                        ActiveSetRow(
                            set: Binding(
                                get: { engine.sets.first(where: { $0.id == set.id }) ?? set },
                                set: { newValue in
                                    engine.updateSet(setId: set.id, updates: { $0 = newValue })
                                }
                            ),
                            setIndex: index,
                            visualIndex: calculateVisualIndex(for: set, at: index),
                            parameterType: .weightReps, // 默认参数类型
                            focusedField: $focusedField,
                            onCycleType: { engine.cycleSetType(for: set.id) },
                            onDelete: { engine.removeSet(setId: set.id) },
                            onCommit: { setId, weight, reps, distance, time in
                                engine.updateSet(setId: setId, updates: { updatedSet in
                                    updatedSet.weight = weight
                                    updatedSet.reps = reps
                                    updatedSet.distance = distance
                                    updatedSet.duration = time
                                }, shouldSave: true)
                            }
                        )
                    }
                }
            }
            
            // Footer (Add Set)
            Button(action: {
                engine.addSet(type: .normal)
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
            }) {
                HStack {
                    Image(systemName: "plus.circle")
                    Text("添加组数")
                }
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
                .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(Color.clear))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.button)
                        .stroke(Theme.primary.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4]))
                )
            }
            .buttonStyle(.plain)
        }
        .padding(Theme.Spacing.base)
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
    }
    
    private func calculateVisualIndex(for set: ActiveSet, at index: Int) -> Int {
        let normalSetsCount = engine.sets.prefix(index + 1).filter { $0.setType == .normal }.count
        return normalSetsCount
    }
}