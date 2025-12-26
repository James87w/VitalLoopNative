//
//  ExerciseDetailView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI
import SwiftData

/// Exercise Detail View - 像素级完美设计
/// 匹配 React 项目的 "Wiki" 风格，提供沉浸式体验
struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var categoryManager = ExerciseCategoryManager.shared
    @State private var muscleManager = TargetMuscleManager.shared
    
    // ✅ OPTIMIZED: 使用 @Query 直接从 SwiftData 查询 Equipment
    @Query(sort: \Equipment.name) private var allEquipment: [Equipment]
    
    // ✅ RESTORED: 完整 UI 已恢复（颜色已通过 Theme 系统正确归一化）
    // ✅ FIXED: updateLastViewedAt() 已注释，防止导航立即返回
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Section 1: Hero Area (4:3 aspect ratio)
                heroSection
                
                // Section 2: Title & Actions
                titleAndActionsSection
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.lg)
                
                // Section 3: Info Chips
                infoChipsSection
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.lg)
                
                // Section 4: Instructions
                instructionsSection
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.xl)
                
                // Section 5: History (Placeholder)
                historySection
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.top, Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.xxxl)
            }
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("完成") {
                    dismiss()
                }
                .foregroundStyle(Theme.primary)
            }
        }
        .onAppear {
            print("✅ ExerciseDetailView appeared for: \(exercise.name)")
            // ✅ FIXED: 注释掉立即更新，防止触发父视图 @Query 刷新导致导航返回
            // updateLastViewedAt() // FIXME: Calling this causes navigation to pop back immediately
            // TODO: 延迟执行或使用其他方式更新 lastViewedAt，避免在 onAppear 中立即修改模型
        }
        .task {
            await categoryManager.loadFromDatabase()
            await muscleManager.loadFromDatabase()
        }
    }
    
    // MARK: - Section 1: Hero Area
    
    private var heroSection: some View {
        ZStack(alignment: .bottom) {
            // Hero Image/Video Area
            // Safe URL validation: Only create URL if string is valid
            if let videoUrlString = exercise.videoUrl,
               !videoUrlString.isEmpty,
               let url = URL(string: videoUrlString),
               url.scheme == "http" || url.scheme == "https" {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        heroPlaceholder
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        heroPlaceholder
                    @unknown default:
                        heroPlaceholder
                    }
                }
            } else {
                heroPlaceholder
            }
            
            // Bottom Gradient Overlay for Text Readability
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.clear,
                    Theme.background.opacity(0.7),
                    Theme.background
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
        }
        .aspectRatio(4/3, contentMode: .fill)
        .frame(maxWidth: .infinity)
        .clipped()
    }
    
    private var heroPlaceholder: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Theme.cardBackground,
                    Theme.cardBackground.opacity(0.8)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: Theme.Spacing.base) {
                Image(systemName: "figure.run")
                    .font(.system(size: 80, weight: .light))
                    .foregroundStyle(Theme.mutedForeground.opacity(0.3))
                
                Text("运动演示")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground.opacity(0.6))
            }
        }
    }
    
    // MARK: - Section 2: Title & Actions
    
    private var titleAndActionsSection: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.base) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(exercise.name)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                    .lineLimit(2)
                
                // Category Badge
                if let category = categoryManager.category(for: exercise.categoryId) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(category.emoji)
                            .font(.system(size: 16))
                        Text(category.displayName)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                    }
                }
            }
            
            Spacer()
            
            // Favorite Button
            Button(action: {
                toggleFavorite()
            }) {
                Image(systemName: exercise.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(exercise.isFavorite ? Color.red : Theme.mutedForeground)
                    .frame(width: 44, height: 44)
                    .background(Theme.cardBackground)
                    .clipShape(Circle())
                    .shadow(color: Theme.Shadow.card, radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Section 3: Info Chips
    
    private var infoChipsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.base) {
            // Target Muscles
            if !exercise.targetMuscleIds.isEmpty {
                chipRow(title: "目标肌肉", items: targetMuscleNames)
            }
            
            // Equipment
            if !exercise.equipmentIds.isEmpty {
                chipRow(title: "所需器械", items: equipmentNames)
            }
            
            // Weight Mechanic (Difficulty)
            chipRow(title: "运动类型", items: [weightMechanicDisplay])
        }
    }
    
    private func chipRow(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(items, id: \.self) { item in
                        InfoChip(text: item)
                    }
                }
                .padding(.horizontal, 1) // Compensate for ScrollView padding
            }
        }
    }
    
    private var targetMuscleNames: [String] {
        exercise.targetMuscleIds
            .map { muscleManager.name(for: $0) }
            .filter { !$0.isEmpty && $0 != "未知肌肉" }
    }
    
    private var equipmentNames: [String] {
        // ✅ OPTIMIZED: 使用 SwiftData Equipment 模型而不是硬编码函数
        let equipmentMap = Dictionary(uniqueKeysWithValues: allEquipment.map { ($0.id, $0.name) })
        return exercise.equipmentIds
            .compactMap { equipmentMap[$0] }
            .filter { !$0.isEmpty }
    }
    
    private var weightMechanicDisplay: String {
        switch exercise.weightMechanic.lowercased() {
        case "standard":
            return "标准"
        case "assisted":
            return "辅助"
        case "bodyweight":
            return "自重"
        default:
            return exercise.weightMechanic.capitalized
        }
    }
    
    // MARK: - Section 4: Instructions
    
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.base) {
            Text("运动说明")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            // Safe unwrapping with fallback chain: exerciseDescription -> instructions -> placeholder
            if let description = exercise.exerciseDescription, !description.isEmpty {
                Text(description)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            } else if let instructions = exercise.instructions, !instructions.isEmpty {
                Text(instructions)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                // Placeholder instructions
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    instructionStep(number: 1, text: "准备起始姿势，确保身体稳定")
                    instructionStep(number: 2, text: "按照正确的动作轨迹执行运动")
                    instructionStep(number: 3, text: "保持核心收紧，控制动作速度")
                    instructionStep(number: 4, text: "完成动作后缓慢恢复到起始位置")
                }
                .padding(Theme.Spacing.base)
                .background(Theme.cardBackground)
                .cornerRadius(Theme.Radius.card)
            }
        }
    }
    
    private func instructionStep(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.base) {
            Text("\(number)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.foreground)
                .frame(width: 32, height: 32)
                .background(Theme.primary.opacity(0.2))
                .foregroundStyle(Theme.primary)
                .clipShape(Circle())
            
            Text(text)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
    
    // MARK: - Section 5: History
    
    private var historySection: some View {
        // ✅ INTEGRATED: 使用 ExerciseHistoryView 显示历史记录
        ExerciseHistoryView(exerciseId: exercise.id)
            .padding(.horizontal, Theme.Spacing.base)
    }
    
    // MARK: - Helper Methods
    
    private func toggleFavorite() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        exercise.isFavorite.toggle()
        
        do {
            try modelContext.save()
        } catch {
            print("❌ Failed to save favorite state: \(error)")
        }
    }
    
    private func updateLastViewedAt() {
        exercise.lastViewedAt = Date()
        
        do {
            try modelContext.save()
        } catch {
            print("❌ Failed to update lastViewedAt: \(error)")
        }
    }
}

// MARK: - Info Chip Component

struct InfoChip: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundStyle(Theme.primary)
            .padding(.horizontal, Theme.Spacing.base)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.primary.opacity(0.15))
            .cornerRadius(Theme.Radius.button)
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(
            exercise: Exercise(
                id: "test",
                name: "Push Up",
                categoryId: 1,
                weightMechanic: "bodyweight",
                targetMuscleIds: [4, 5, 6],
                equipmentIds: [],
                exerciseDescription: "这是一个经典的胸部训练动作，可以有效锻炼胸大肌、前三角肌和肱三头肌。"
            )
        )
    }
}
