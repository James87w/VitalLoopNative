//
//  ActiveSetRowGridContent.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  Active Set Row Grid Content - 活动组数行 Grid 内容
//  ✅ 返回 GridRow，实现严格的列对齐和复杂的文本对齐规则

import SwiftUI

/// 活动组数行 Grid 内容组件
/// ✅ 返回 GridRow，实现严格的列对齐
struct ActiveSetRowGridContent: View {
    @Binding var set: ActiveSet
    let setIndex: Int
    let visualIndex: Int
    let previousSet: ActiveSet?
    let historyLog: WorkoutSetLog?
    let onCycleType: () -> Void
    let onDelete: () -> Void
    
    @State private var weightText: String = ""
    @State private var repsText: String = ""
    @FocusState private var focusedField: Field?
    @State private var swipeOffset: CGFloat = 0
    
    enum Field {
        case weight, reps
    }
    
    // ✅ 上次数据（优先显示历史数据）
    private var previousData: String {
        if let history = historyLog {
            if let weight = history.weight, let reps = history.reps {
                return String(format: "%.1f × %d", weight, reps)
            } else if let weight = history.weight {
                return String(format: "%.1f kg", weight)
            } else if let reps = history.reps {
                return "\(reps) 次"
            }
        }
        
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
    
    // ✅ Set Type Badge 显示内容
    private var setTypeBadgeContent: String {
        if set.setType == .normal {
            return visualIndex > 0 ? "\(visualIndex)" : "1"
        } else {
            switch set.setType {
            case .warmup: return "W"
            case .drop: return "D"
            case .failure: return "F"
            case .amrap: return "A"
            case .normal: return "\(visualIndex)"
            }
        }
    }
    
    // ✅ 计算数据组参数数量（用于对齐规则）
    private var dataParamCount: Int {
        var count = 0
        if set.weight != nil { count += 1 }
        if set.reps != nil { count += 1 }
        if set.distance != nil { count += 1 }
        if set.duration != nil { count += 1 }
        return count
    }
    
    var body: some View {
        // ✅ 滑动删除容器
        ZStack(alignment: .trailing) {
            // ✅ 删除按钮背景（滑动时显示）
            if swipeOffset < 0 {
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        swipeOffset = 0
                    }
                    // 延迟执行删除，让动画完成
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onDelete()
                    }
                }) {
                    HStack {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("删除")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 80)
                    .frame(maxHeight: .infinity)
                    .background(Color.red)
                }
            }
            
            // ✅ GridRow 内容
            GridRow {
                // Column 1: Set Type Badge (Center Aligned)
                Button(action: {
                    onCycleType()
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                }) {
                    Text(setTypeBadgeContent)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 24)
                        .background(
                            Capsule()
                                .fill(set.setType.color)
                        )
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Normal") { set.setType = .normal }
                    Button("Warmup") { set.setType = .warmup }
                    Button("Drop") { set.setType = .drop }
                    Button("Failure") { set.setType = .failure }
                    Button("AMRAP") { set.setType = .amrap }
                }
                .gridColumnAlignment(.center)
                
                // Column 2: Previous Data (Center Aligned)
                Text(previousData)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground.opacity(0.6))
                    .gridColumnAlignment(.center)
                
                // Column 3: Data Group (Complex Alignment Rules)
                dataGroupView
                    .gridColumnAlignment(.center)
                
                // Column 4: Status Ring (Center Aligned)
                Button(action: {
                    switch set.status {
                    case .pending:
                        set.status = .completed
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                    case .completed:
                        set.status = .failed
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.error)
                    case .failed:
                        set.status = .pending
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                    }
                }) {
                    Image(systemName: set.status.iconName)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(set.status.color)
                }
                .buttonStyle(.plain)
                .gridColumnAlignment(.center)
            }
            .offset(x: swipeOffset)
            .background(
                // ✅ 完成状态：轻微背景色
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
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // ✅ 只允许向左滑动
                        if value.translation.width < 0 {
                            swipeOffset = max(value.translation.width, -80)
                        }
                    }
                    .onEnded { value in
                        // ✅ 如果滑动超过阈值，保持打开；否则回弹
                        if value.translation.width < -40 {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                swipeOffset = -80
                            }
                        } else {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                swipeOffset = 0
                            }
                        }
                    }
            )
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
    
    // MARK: - Data Group View (Complex Alignment)
    
    /// 数据组视图（根据参数数量实现不同的对齐规则）
    private var dataGroupView: some View {
        Group {
            // ✅ 当前实现：只支持 Weight 和 Reps（最常见的组合）
            // 2 个参数：左项右对齐，右项左对齐（向中心靠拢）
            HStack(spacing: 8) {
                weightInputView
                    .frame(maxWidth: .infinity, alignment: .trailing) // ✅ 右对齐
                
                repsInputView
                    .frame(maxWidth: .infinity, alignment: .leading) // ✅ 左对齐
            }
        }
    }
    
    // MARK: - Input Views
    
    private var weightInputView: some View {
        TextField("kg", text: $weightText)
            .keyboardType(.decimalPad)
            .textFieldStyle(.plain)
            .font(.system(size: 15, weight: .medium, design: .rounded))
            .foregroundStyle(Theme.foreground)
            .multilineTextAlignment(.trailing) // ✅ 右对齐
            .frame(width: 70)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(focusedField == .weight ? Theme.primary.opacity(0.5) : Theme.border.opacity(0.3), lineWidth: 1)
            )
            .focused($focusedField, equals: .weight)
            .onChange(of: weightText) { oldValue, newValue in
                if let weight = Double(newValue) {
                    set.weight = weight
                } else if newValue.isEmpty {
                    set.weight = nil
                }
            }
            .onAppear {
                if let weight = set.weight {
                    weightText = String(format: "%.1f", weight)
                }
            }
    }
    
    private var repsInputView: some View {
        TextField("次", text: $repsText)
            .keyboardType(.numberPad)
            .textFieldStyle(.plain)
            .font(.system(size: 15, weight: .medium, design: .rounded))
            .foregroundStyle(Theme.foreground)
            .multilineTextAlignment(.leading) // ✅ 左对齐
            .frame(width: 60)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(focusedField == .reps ? Theme.primary.opacity(0.5) : Theme.border.opacity(0.3), lineWidth: 1)
            )
            .focused($focusedField, equals: .reps)
            .onChange(of: repsText) { oldValue, newValue in
                if let reps = Int(newValue) {
                    set.reps = reps
                } else if newValue.isEmpty {
                    set.reps = nil
                }
            }
            .onAppear {
                if let reps = set.reps {
                    repsText = String(reps)
                }
            }
    }
}

