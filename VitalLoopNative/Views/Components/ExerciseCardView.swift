//
//  ExerciseCardView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI
import SwiftData

struct ExerciseCardView: View {
    let exercise: Exercise
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        ZStack {
            // Background with gradient
            RoundedRectangle(cornerRadius: Theme.Radius.md)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Theme.cardBackground,
                            Theme.cardBackground.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Theme.Shadow.card, radius: 6, x: 0, y: 3)
            
            // Watermark Icon (centered, large, low opacity)
            Image(systemName: "dumbbell.fill")
                .font(.system(size: 60, weight: .light))
                .foregroundStyle(Theme.mutedForeground.opacity(0.15))
            
            // Content Overlay
            VStack(alignment: .leading, spacing: 0) {
                // Favorite Button (Top Trailing)
                // Use onTapGesture with stopsPropagation to prevent NavigationLink from firing
                HStack {
                    Spacer()
                    Button(action: {
                        toggleFavorite()
                    }) {
                        Image(systemName: exercise.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(exercise.isFavorite ? Color.red : Theme.mutedForeground)
                    }
                    .buttonStyle(.plain)
                    .contentShape(Rectangle())
                }
                .padding(.top, Theme.Spacing.sm)
                .padding(.trailing, Theme.Spacing.sm)
                
                Spacer()
                
                // Text Content (Bottom Leading)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(exercise.name)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.foreground)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    
                    // Muscle Group Subtitle
                    if !exercise.targetMuscleIds.isEmpty {
                        Text(muscleGroupText)
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                            .lineLimit(1)
                    }
                }
                .padding(Theme.Spacing.base)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .aspectRatio(0.85, contentMode: .fit)
    }
    
    // MARK: - Muscle Group Text
    
    private var muscleGroupText: String {
        let muscles = exercise.targetMuscleIds.prefix(2).compactMap { id in
            TargetMuscleManager.shared.name(for: id)
        }
        return muscles.joined(separator: ", ")
    }
    
    // MARK: - Favorite Toggle
    
    private func toggleFavorite() {
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Toggle favorite state
        exercise.isFavorite.toggle()
        
        // Save to model context
        do {
            try modelContext.save()
        } catch {
            print("❌ Failed to save favorite state: \(error)")
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: Theme.Spacing.base) {
        ExerciseCardView(
            exercise: Exercise(
                id: "1",
                name: "Bench Press",
                categoryId: 1,
                weightMechanic: "weight",
                targetMuscleIds: [5, 3], // 胸部、三头肌
                equipmentIds: [2, 3] // 杠铃、器械
            )
        )
        
        ExerciseCardView(
            exercise: Exercise(
                id: "2",
                name: "Push-ups",
                categoryId: 1,
                weightMechanic: "bodyweight",
                targetMuscleIds: [5, 6], // 胸部、腹部
                equipmentIds: [4] // 自重
            )
        )
    }
    .padding()
    .background(Theme.background)
}

