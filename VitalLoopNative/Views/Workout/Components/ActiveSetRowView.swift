//
//  ActiveSetRowView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Active Set Row View - 活动组数行视图（重构版）
//  ✅ 基于稳定的 UUID，不依赖索引
//  ✅ Fix: 移除 Preview 中的显式 return

import SwiftUI

/// 活动组数行视图（重构版）
/// ✅ 基于稳定的 UUID，提供高性能输入体验
struct ActiveSetRowView: View {
    @Binding var set: ActiveSet
    let setNumber: Int
    let previousSet: ActiveSet? // ✅ 上一个组的数据（用于显示"上次"列）
    let historyLog: WorkoutSetLog? // ✅ 历史数据（Ghost Data）- 对应组号的历史记录
    @State private var weightText: String = ""
    @State private var repsText: String = ""
    @FocusState private var focusedField: Field?
    
    enum Field {
        case weight, reps
    }
    
    // ✅ 上次数据（优先显示历史数据，如果没有则显示 previousSet）
    private var previousData: String {
        // 优先使用历史数据（Ghost Data）
        if let history = historyLog {
            // 优先显示 weight × reps（如果两者都有）
            if let weight = history.weight, let reps = history.reps {
                return String(format: "%.1f × %d", weight, reps)
            } else if let weight = history.weight {
                return String(format: "%.1f kg", weight)
            } else if let reps = history.reps {
                return "\(reps) 次"
            } else if let distance = history.distance {
                return String(format: "%.1f km", distance / 1000.0) // 转换为 km
            } else if let duration = history.duration {
                let minutes = duration / 60
                let seconds = duration % 60
                return String(format: "%d:%02d", minutes, seconds)
            }
        }
        
        // 回退到 previousSet（当前会话中的上一个组）
        if let previous = previousSet {
            if let weight = previous.weight, let reps = previous.reps {
                return String(format: "%.1f × %d", weight, reps)
            } else if let weight = previous.weight {
                return String(format: "%.1f kg", weight)
            } else if let reps = previous.reps {
                return "\(reps) 次"
            }
        }
        
        return "—"
    }
    
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            // Column 1: Set Number
            Text("\(setNumber + 1)")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
                .frame(width: 32, alignment: .center)
            
            // Column 2: Previous Data (Gray)
            Text(previousData)
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.mutedForeground.opacity(0.6))
                .frame(width: 60, alignment: .leading)
            
            // Column 3: Weight Input (kg)
            TextField("kg", text: $weightText)
                .keyboardType(.decimalPad)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .multilineTextAlignment(.center)
                .frame(width: 70)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(Theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .stroke(focusedField == .weight ? Theme.primary.opacity(0.5) : Theme.border.opacity(0.3), lineWidth: 1)
                )
                .focused($focusedField, equals: .weight)
                .onChange(of: weightText) { oldValue, newValue in
                    // ✅ 更新 set.weight（通过 Binding 自动同步）
                    if let weight = Double(newValue) {
                        set.weight = weight
                    } else if newValue.isEmpty {
                        set.weight = nil
                    }
                }
                .onAppear {
                    // 初始化文本字段
                    if let weight = set.weight {
                        weightText = String(format: "%.1f", weight)
                    }
                }
            
            // Column 4: Reps Input
            TextField("次", text: $repsText)
                .keyboardType(.numberPad)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .multilineTextAlignment(.center)
                .frame(width: 60)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(Theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .stroke(focusedField == .reps ? Theme.primary.opacity(0.5) : Theme.border.opacity(0.3), lineWidth: 1)
                )
                .focused($focusedField, equals: .reps)
                .onChange(of: repsText) { oldValue, newValue in
                    // ✅ 更新 set.reps（通过 Binding 自动同步）
                    if let reps = Int(newValue) {
                        set.reps = reps
                    } else if newValue.isEmpty {
                        set.reps = nil
                    }
                }
                .onAppear {
                    // 初始化文本字段
                    if let reps = set.reps {
                        repsText = String(reps)
                    }
                }
            
            // Column 5: Checkmark Button
            Button(action: {
                // ✅ 使用 status enum 切换状态
                set.status = set.status == .completed ? .pending : .completed
                
                // ✅ 触觉反馈
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            }) {
                Image(systemName: set.status.iconName)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(set.status.color)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.sm)
        .background(
            // ✅ 完成状态：轻微绿色背景或降低不透明度
            set.status == .completed
                ? Color(hex: "10B981").opacity(0.1)
                : set.status == .failed
                    ? Color(hex: "FF3B30").opacity(0.1)
                    : Theme.background.opacity(0.3)
        )
        .cornerRadius(Theme.Radius.small)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.small)
                .stroke(
                    set.status == .completed
                        ? Theme.success.opacity(0.3)
                        : set.status == .failed
                            ? Color(hex: "FF3B30").opacity(0.3)
                            : Color.clear,
                    lineWidth: 1
                )
        )
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    focusedField = nil
                }
                .foregroundStyle(Theme.primary)
            }
        }
    }
}

#Preview {
    let firstSet = ActiveSet(weight: 60, reps: 10, status: .pending)
    let secondSet = ActiveSet(weight: 65, reps: 8, status: .completed)
    let historyLog = WorkoutSetLog(weight: 55, reps: 12, distance: nil, duration: nil)
    
    // ✅ Fix: Implicit return (remove 'return' keyword)
    VStack {
        ActiveSetRowView(
            set: .constant(firstSet),
            setNumber: 0,
            previousSet: nil,
            historyLog: historyLog
        )
        
        ActiveSetRowView(
            set: .constant(secondSet),
            setNumber: 1,
            previousSet: firstSet,
            historyLog: nil
        )
    }
    .padding()
    .background(Theme.background)
}