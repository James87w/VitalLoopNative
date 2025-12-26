//
//  ActiveSetRow.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//
//  ✅ Fixed: distance 类型适配为 Int

import SwiftUI

enum WorkoutFocusField: Hashable {
    case weight(UUID)
    case reps(UUID)
    case distance(UUID)
    case time(UUID)
    
    var setId: UUID {
        switch self {
        case .weight(let id), .reps(let id), .distance(let id), .time(let id):
            return id
        }
    }
}

struct ActiveSetRow: View {
    @Binding var set: ActiveSet
    let setIndex: Int
    let visualIndex: Int
    let parameterType: ExerciseParameterType
    @FocusState.Binding var focusedField: WorkoutFocusField?
    
    var onCycleType: () -> Void
    var onDelete: () -> Void
    // ✅ 更新回调参数 distance 为 Int?
    var onCommit: (_ setId: UUID, _ weight: Double?, _ reps: Int?, _ distance: Int?, _ time: Int?) -> Void
    
    @State private var weightBuffer: String = ""
    @State private var repsBuffer: String = ""
    @State private var distBuffer: String = ""
    @State private var timeBuffer: String = ""
    
    var body: some View {
        Group {
            badgeCell
            dataCell
            interactionCell
        }
        .onAppear { syncFromModel() }
        .onChange(of: set) { _, _ in syncFromModel() }
        .onChange(of: focusedField) { oldValue, newValue in
            if let oldField = oldValue, oldField.setId == set.id {
                if newValue?.setId != set.id {
                    commitChanges()
                }
            }
        }
        .onSubmit { commitChanges() }
    }
    
    private var badgeCell: some View {
        Button(action: {
            onCycleType()
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }) {
            Text(badgeText)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 60, height: 24)
                .background(Capsule().fill(set.setType.color))
        }
        .buttonStyle(.plain)
    }
    
    private var dataCell: some View {
        HStack(spacing: Theme.Spacing.sm) {
            switch parameterType {
            case .weightReps:
                weightInputField; repsInputField
            case .weightOnly:
                weightInputField
            case .repsOnly:
                repsInputField
            case .distanceTime:
                distanceInputField; timeInputField
            case .timeOnly:
                timeInputField
            case .distanceOnly:
                distanceInputField
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var interactionCell: some View {
        HStack(spacing: Theme.Spacing.md) {
            statusRingButton
            deleteButton
        }
        .frame(width: 100)
    }
    
    // MARK: - Inputs
    
    private var weightInputField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField(UserPreferences.shared.getUnitString(for: .weight), text: $weightBuffer)
                .keyboardType(.decimalPad)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .multilineTextAlignment(.trailing)
                .frame(width: 70)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xs)
                .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(Color.systemGray6))
                .focused($focusedField, equals: .weight(set.id))
        }
    }
    
    private var repsInputField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField("Reps", text: $repsBuffer)
                .keyboardType(.numberPad)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .multilineTextAlignment(.leading)
                .frame(width: 60)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xs)
                .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(Color.systemGray6))
                .focused($focusedField, equals: .reps(set.id))
        }
    }
    
    private var distanceInputField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField(UserPreferences.shared.getUnitString(for: .distance), text: $distBuffer)
                .keyboardType(.numberPad) // ✅ Int 使用 numberPad
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .multilineTextAlignment(.trailing)
                .frame(width: 70)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xs)
                .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(Color.systemGray6))
                .focused($focusedField, equals: .distance(set.id))
        }
    }
    
    private var timeInputField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            TextField("sec", text: $timeBuffer)
                .keyboardType(.numberPad)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .multilineTextAlignment(.leading)
                .frame(width: 60)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xs)
                .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(Color.systemGray6))
                .focused($focusedField, equals: .time(set.id))
        }
    }
    
    private var statusRingButton: some View {
        Button(action: {
            commitChanges()
            let generator = UINotificationFeedbackGenerator()
            switch set.status {
            case .pending:
                set.status = .completed
                generator.notificationOccurred(.success)
            case .completed:
                set.status = .failed
                generator.notificationOccurred(.error)
            case .failed:
                set.status = .pending
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
            }
        }) {
            Image(systemName: set.status.iconName)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(set.status.color)
        }
        .buttonStyle(.plain)
    }
    
    private var deleteButton: some View {
        Button(action: {
            onDelete()
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }) {
            Image(systemName: "trash")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Theme.destructive)
        }
        .buttonStyle(.plain)
    }
    
    private var badgeText: String {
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
    
    private func syncFromModel() {
        if case .weight(let id) = focusedField, id == set.id {} else {
            weightBuffer = set.weight.map { String(format: "%.1f", $0) } ?? ""
        }
        if case .reps(let id) = focusedField, id == set.id {} else {
            repsBuffer = set.reps.map { String($0) } ?? ""
        }
        // ✅ Distance Int 处理
        if case .distance(let id) = focusedField, id == set.id {} else {
            distBuffer = set.distance.map { String($0) } ?? ""
        }
        if case .time(let id) = focusedField, id == set.id {} else {
            timeBuffer = set.duration.map { String($0) } ?? ""
        }
    }
    
    private func commitChanges() {
        let weight: Double? = weightBuffer.isEmpty ? nil : Double(weightBuffer)
        let reps: Int? = repsBuffer.isEmpty ? nil : Int(repsBuffer)
        // ✅ Distance Int 处理
        let distance: Int? = distBuffer.isEmpty ? nil : Int(distBuffer)
        let time: Int? = timeBuffer.isEmpty ? nil : Int(timeBuffer)
        
        onCommit(set.id, weight, reps, distance, time)
    }
}

extension Color {
    static var systemGray6: Color {
        Color(white: 0.11, opacity: 1.0)
    }
}