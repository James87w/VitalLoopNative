//
//  ActiveSessionView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-25.
//
//  ✅ Fixed: Remove 'return' in Preview

import SwiftUI
import Combine
import SwiftData

struct ActiveSessionView: View {
    @Environment(WorkoutSessionManager.self) private var sessionManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var elapsedTime: TimeInterval = 0
    @State private var showExercisePicker = false
    @FocusState private var isKeyboardActive: Bool
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: Theme.Spacing.xl) {
                        timerSection
                            .padding(.top, Theme.Spacing.xxl)
                        
                        exercisesListSection
                            .padding(.horizontal, Theme.Spacing.base)
                        
                        Spacer()
                            .frame(height: 100)
                    }
                }
                .background(Theme.background)
                .onTapGesture {
                    isKeyboardActive = false
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil, from: nil, for: nil
                    )
                }
                
                finishButton
                    .padding(.horizontal, Theme.Spacing.base)
                    .padding(.vertical, Theme.Spacing.base)
                    .padding(.bottom, Theme.Spacing.base)
                    .background(
                        Theme.background
                            .shadow(color: Theme.Shadow.medium, radius: 8, x: 0, y: -4)
                    )
                    .frame(minHeight: 60)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .navigationTitle("训练中")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        sessionManager.minimizeSession()
                    }) {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.foreground)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("结束") {
                        endSession()
                    }
                    .foregroundStyle(Theme.destructive)
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        isKeyboardActive = false
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .foregroundStyle(Theme.primary)
                }
            }
            .onAppear {
                startTimer()
            }
            .onDisappear {
                stopTimer()
            }
            .onReceive(Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()) { _ in
                updateElapsedTime()
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .background || newPhase == .inactive {
                    saveAllExercises()
                }
            }
            .sheet(isPresented: $showExercisePicker) {
                ExerciseSelectionView(
                    onExerciseSelected: { exercise in
                        sessionManager.addExercise(
                            exerciseId: exercise.id,
                            exerciseName: exercise.name
                        )
                        showExercisePicker = false
                    },
                    onCancel: {
                        showExercisePicker = false
                    }
                )
            }
        }
    }
    
    // MARK: - Sections
    
    private var timerSection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(formatTime(elapsedTime))
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.primary)
                .monospacedDigit()
            
            Text("训练时长")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xxl)
        .background(
            Color(hex: "1C1C1E").opacity(0.6)
                .overlay(LinearGradient(gradient: Gradient(colors: [Theme.primary.opacity(0.1), Color.clear]), startPoint: .top, endPoint: .bottom))
        )
        .cornerRadius(Theme.Radius.md)
        .padding(.horizontal, Theme.Spacing.base)
    }
    
    private var exercisesListSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if sessionManager.activeExerciseEngines.isEmpty {
                VStack(spacing: Theme.Spacing.md) {
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 48, weight: .light))
                        .foregroundStyle(Theme.mutedForeground.opacity(0.4))
                    Text("暂无运动")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.foreground)
                    Button(action: { showExercisePicker = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("添加运动")
                        }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.base)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.primary)
                        .cornerRadius(Theme.Radius.button)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(Theme.Spacing.xl)
                .background(Theme.cardBackground)
                .cornerRadius(Theme.Radius.card)
            } else {
                Button(action: { showExercisePicker = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("添加运动")
                    }
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(RoundedRectangle(cornerRadius: Theme.Radius.button).fill(Theme.primary.opacity(0.1)))
                }
                .buttonStyle(.plain)
                .padding(.bottom, Theme.Spacing.sm)
                
                ForEach(sessionManager.activeExerciseEngines) { engine in
                    ActiveExerciseBlock(
                        engine: engine,
                        onDelete: {
                            sessionManager.removeExercise(id: engine.id)
                        }
                    )
                }
            }
        }
    }
    
    private var finishButton: some View {
        Button(action: { finishWorkout() }) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("完成训练")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.base)
            .background(LinearGradient(gradient: Gradient(colors: [Theme.primary, Color(hex: "16A085")]), startPoint: .leading, endPoint: .trailing))
            .cornerRadius(Theme.Radius.button)
            .shadow(color: Theme.Shadow.medium, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Logic
    
    private func startTimer() { updateElapsedTime() }
    
    private func updateElapsedTime() {
        guard let startedAt = sessionManager.startedAt else { return }
        elapsedTime = Date().timeIntervalSince(startedAt)
    }
    
    private func stopTimer() { }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        return hours > 0 ? String(format: "%d:%02d:%02d", hours, minutes, seconds) : String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func saveAllExercises() {
        guard let workout = sessionManager.currentWorkout else { return }
        Task {
            for engine in sessionManager.activeExerciseEngines {
                await engine.saveToDatabase(workout: workout)
            }
        }
    }
    
    private func finishWorkout() {
        Task { @MainActor in
            isKeyboardActive = false
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            try? await Task.sleep(for: .seconds(0.15))
            
            saveAllExercises()
            
            dismiss()
            try? await Task.sleep(for: .seconds(0.1))
            sessionManager.endSession()
        }
    }
    
    private func endSession() {
        finishWorkout()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Workout.self, configurations: config)
    let actor = DatabaseActor(modelContainer: container)
    let manager = WorkoutSessionManager(modelContext: container.mainContext, databaseActor: actor)
    
    let workout = Workout(id: "demo", userId: "user", name: "Leg Day", startedAt: Date())
    manager.startSession(workout: workout)
    
    // ✅ Fix: Removed 'return' here
    ActiveSessionView()
        .environment(manager)
        .modelContainer(container)
}