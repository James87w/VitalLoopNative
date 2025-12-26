//
//  ExerciseFilterView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI

// MARK: - Exercise Filter State

struct ExerciseFilterState {
    var searchText: String = ""
    var selectedBodyRegions: Set<String> = []
    var selectedEquipment: Set<String> = []
    var selectedMuscles: Set<String> = []
    var isExpanded: Bool = false
    
    /// 计算当前激活的过滤器总数
    var activeFilterCount: Int {
        selectedBodyRegions.count + selectedEquipment.count + selectedMuscles.count
    }
    
    /// 是否有任何激活的过滤器
    var hasActiveFilters: Bool {
        activeFilterCount > 0
    }
    
    /// 清除所有过滤器
    mutating func clearAll() {
        selectedBodyRegions.removeAll()
        selectedEquipment.removeAll()
        selectedMuscles.removeAll()
    }
}

// MARK: - Exercise Filter View

struct ExerciseFilterView: View {
    @Binding var filterState: ExerciseFilterState
    
    // 动态过滤器选项（从数据库数据中提取）
    let availableBodyRegions: [String]
    let availableEquipment: [String]
    let availableMuscles: [String]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header: Filter Toggle
            filterHeader
            
            // Expanded Content
            if filterState.isExpanded {
                expandedContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Theme.cardBackground)
        .cornerRadius(Theme.Radius.card)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(Theme.border.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Filter Header
    
    private var filterHeader: some View {
        HStack(spacing: Theme.Spacing.base) {
            // Filter Icon
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.primary)
            
            // Filter Count Text
            Text("Filters")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            // Active Filter Count Badge
            if filterState.hasActiveFilters {
                Text("(\(filterState.activeFilterCount))")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.primary)
            }
            
            Spacer()
            
            // Clear All Button (only show when filters are active)
            if filterState.hasActiveFilters {
                Button(action: {
                    withAnimation {
                        filterState.clearAll()
                    }
                    
                    // Haptic feedback
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }) {
                    Text("Clear")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.primary)
                }
                .buttonStyle(.plain)
            }
            
            // Chevron Icon
            Image(systemName: filterState.isExpanded ? "chevron.up" : "chevron.down")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.mutedForeground)
                .animation(.none, value: filterState.isExpanded)
        }
        .padding(Theme.Spacing.base)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.small)
                .fill(Theme.cardBackground.opacity(0.5))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                filterState.isExpanded.toggle()
            }
            
            // Haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
    }
    
    // MARK: - Expanded Content
    
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Divider()
                .background(Theme.border.opacity(0.3))
            
            // Section 1: Body Regions
            filterSection(
                title: "Body Region",
                options: availableBodyRegions,
                selectedItems: $filterState.selectedBodyRegions
            )
            
            Divider()
                .background(Theme.border.opacity(0.3))
            
            // Section 2: Equipment
            filterSection(
                title: "Equipment",
                options: availableEquipment,
                selectedItems: $filterState.selectedEquipment
            )
            
            Divider()
                .background(Theme.border.opacity(0.3))
            
            // Section 3: Muscle Groups
            filterSection(
                title: "Target Muscle",
                options: availableMuscles,
                selectedItems: $filterState.selectedMuscles
            )
        }
        .padding(Theme.Spacing.base)
    }
    
    // MARK: - Filter Section
    
    private func filterSection(
        title: String,
        options: [String],
        selectedItems: Binding<Set<String>>
    ) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            // Section Title
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            // Chip Grid or Empty State
            if options.isEmpty {
                Text("No options available")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
                    .padding(.vertical, Theme.Spacing.xs)
            } else {
                FilterFlowLayout(spacing: Theme.Spacing.sm) {
                    ForEach(options, id: \.self) { option in
                        FilterChip(
                            title: option,
                            isSelected: selectedItems.wrappedValue.contains(option)
                        ) {
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                                if selectedItems.wrappedValue.contains(option) {
                                    selectedItems.wrappedValue.remove(option)
                                } else {
                                    selectedItems.wrappedValue.insert(option)
                                }
                            }
                            
                            // Haptic feedback
                            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                            impactFeedback.impactOccurred()
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(isSelected ? .white : Theme.foreground)
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.vertical, Theme.Spacing.sm)
                .background(
                    Capsule()
                        .fill(isSelected ? Theme.primary : Theme.secondary.opacity(0.2))
                )
                .overlay(
                    Capsule()
                        .stroke(
                            isSelected ? Color.clear : Theme.border.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout (Wrapping Layout)

private struct FilterFlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX,
                                      y: bounds.minY + result.frames[index].minY),
                          proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            self.size = CGSize(
                width: maxWidth,
                height: currentY + lineHeight
            )
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: Theme.Spacing.base) {
        ExerciseFilterView(
            filterState: .constant(ExerciseFilterState(
                selectedBodyRegions: ["Upper Body"],
                selectedEquipment: ["Dumbbell", "Barbell"],
                selectedMuscles: ["Chest"],
                isExpanded: true
            )),
            availableBodyRegions: ["Upper Body", "Lower Body", "Core", "Full Body"],
            availableEquipment: ["Bodyweight", "Dumbbell", "Barbell", "Cable", "Machine"],
            availableMuscles: ["Chest", "Back", "Shoulders", "Biceps", "Triceps"]
        )
        
        ExerciseFilterView(
            filterState: .constant(ExerciseFilterState(
                isExpanded: false
            )),
            availableBodyRegions: ["Upper Body", "Lower Body"],
            availableEquipment: ["Dumbbell"],
            availableMuscles: ["Chest"]
        )
    }
    .padding()
    .background(Theme.background)
}

