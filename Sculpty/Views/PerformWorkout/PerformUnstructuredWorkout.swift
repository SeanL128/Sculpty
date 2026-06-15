//
//  PerformUnstructuredWorkout.swift
//  Sculpty
//
//  Created by Sean Lindsay on 10/25/25.
//

import SwiftUI
import SwiftData
import ActivityKit

struct PerformUnstructuredWorkout: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject private var settings: CloudSettings
    
    let log: WorkoutLog
    let workout: Workout
    
    @StateObject private var restTimer: RestTimer = RestTimer()
    
    @StateObject private var activityManager = WorkoutActivityManager.shared
    @State private var activityUpdateTimer: Timer?
    
    @State private var totalTimer: Timer?
    @State private var totalTime: Double
    
    @State private var finishWorkoutSelection: Bool = false
    @State private var confirmDelete: Bool = false
    
    @State private var nextExercise: Exercise?
    
    private var sortedExercises: [WorkoutExercise] {
        workout.exercises.sorted { $0.index < $1.index }
    }
    private var sortedExerciseLogs: [ExerciseLog] {
        log.exerciseLogs.sorted { $0.index < $1.index }
    }
    @State private var types: [ExerciseType] = []
    
    init(log: WorkoutLog) {
        self.log = log
        workout = log.workout ?? Workout()
        
        totalTime = log.getLength()
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ColorManager.background
                    .ignoresSafeArea(edges: .all)
                
                VStack(alignment: .leading, spacing: .spacingXS) {
                    ContainerViewHeader(title: log.workout?.name ?? "Workout", trailingItems: {
                        Button {
                            Popup.show(content: {
                                ConfirmationPopup(
                                    selection: $confirmDelete,
                                    promptText: "Delete \(log.workout?.name ?? "Workout") Log?",
                                    resultText: "This cannot be undone. This log will not be included in your stats.",
                                    cancelText: "Cancel",
                                    confirmText: "Delete"
                                )
                            })
                        } label: {
                            Image(systemName: "xmark")
                                .pageTitleImage()
                        }
                        .textColor()
                        .animatedButton(feedback: .warning)
                        .onChange(of: confirmDelete) {
                            if confirmDelete {
                                restTimer.stop(cancelNotification: true)
                                
                                totalTimer?.invalidate()
                                totalTimer = nil
                                
                                do {
                                    log.completed = true
                                    
                                    try context.save()
                                    
                                    for exerciseLog in log.exerciseLogs {
                                        for setLog in exerciseLog.setLogs {
                                            context.delete(setLog)
                                        }
                                        
                                        try context.save()
                                        
                                        context.delete(exerciseLog)
                                    }
                                    
                                    if let workout = log.workout, workout.unstructured {
                                        context.delete(workout)
                                    }
                                    
                                    context.delete(log)
                                    
                                    try context.save()
                                    
                                    Toast.show("\(log.workout?.name ?? "Workout") log deleted", "trash")
                                    
                                    dismiss()
                                } catch {
                                    debugLog("Error: \(error.localizedDescription)")
                                }
                            }
                        }
                        
                        Button {
                            if log.completed {
                                Popup.show(content: {
                                    WorkoutSummaryPopup(log: log)
                                })
                            } else {
                                Popup.show(content: {
                                    ConfirmationPopup(
                                        selection: $finishWorkoutSelection,
                                        promptText: "Finish \(log.workout?.name ?? "Workout")?",
                                        cancelText: "Cancel",
                                        confirmText: "Finish",
                                        confirmColor: ColorManager.text,
                                        confirmFeedback: .success
                                    )
                                })
                            }
                        } label: {
                            Image(systemName: log.completed ? "checkmark.circle.fill" : "checkmark.circle")
                                .pageTitleImage()
                        }
                        .textColor()
                        .animatedButton(feedback: log.completed ? .selection : .warning)
                    })
                    
                    VStack(alignment: .leading, spacing: .spacingS) {
                        NavigationLink {
                            SelectExercise(selectedExercise: $nextExercise)
                        } label: {
                            HStack(alignment: .center, spacing: .spacingXS) {
                                Image(systemName: "plus")
                                    .bodyImage(weight: .bold)
                                
                                Text("Add Exercise")
                                    .bodyText()
                            }
                        }
                        .textColor()
                        .animatedButton()
                        .onChange(of: nextExercise) {
                            if nextExercise != nil {
                                let nextIndex = (workout.exercises.map { $0.index }.max() ?? -1) + 1
                                let newExercise = WorkoutExercise(index: nextIndex, exercise: nextExercise)
                                let newExerciseLog = ExerciseLog(index: nextIndex, exercise: newExercise)
                                
                                let newSet = ExerciseSet(index: 0, type: newExercise.exercise?.type ?? .weight)
                                newExercise.sets.append(newSet)
                                newExerciseLog.setLogs.append(SetLog(from: newSet))
                                
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    workout.exercises.append(newExercise)
                                    log.exerciseLogs.append(newExerciseLog)
                                }
                                
                                nextExercise = nil
                            }
                        }
                        .padding(.bottom, .spacingM)
                        
                        if !sortedExerciseLogs.isEmpty {
                            TabView {
                                ForEach(sortedExerciseLogs, id: \.id) { exerciseLog in
                                    VStack {
                                        PerformExercise(workoutLog: log, exerciseLog: exerciseLog, restTimer: restTimer)
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                            }
                            .tabViewStyle(.page(indexDisplayMode: .always))
                            .indexViewStyle(.page(backgroundDisplayMode: .interactive))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            VStack(alignment: .center) {
                                Spacer()
                                
                                EmptyState(
                                    image: "magnifyingglass",
                                    text: "No exercises found",
                                    subtext: "Try adding one to get started"
                                )
                                .padding(.bottom, .spacingXL)
                                
                                Spacer()
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: .spacingM) {
                            VStack(alignment: .leading, spacing: .spacingS) {
                                Text("Rest Time: \(restTimer.timeString())")
                                    .bodyText()
                                    .monospacedDigit()
                                
                                Text("Total Time: \(lengthToString(length: totalTime))")
                                    .bodyText()
                                    .monospacedDigit()
                            }
                            .secondaryColor()
                        }
                    }
                }
                .padding(.top, .spacingM)
                .padding(.bottom, .spacingXS)
                .padding(.horizontal, .spacingL)
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                totalTime = log.getLength()
                
                totalTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    totalTime = log.getLength()
                }
                
                if settings.enableLiveActivities {
                    activityManager.registerActiveWorkout(log)
                    
                    if !activityManager.hasActiveLiveActivity {
                        activityManager.startWorkoutActivity(for: log)
                    }
                    
                    activityUpdateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                        activityManager.updateWorkoutActivity(for: log)
                    }
                }
            }
            .onDisappear {
                totalTimer?.invalidate()
                totalTimer = nil
                
                activityUpdateTimer?.invalidate()
                activityUpdateTimer = nil
                
                activityManager.removeActiveWorkout(log.id.uuidString)
            }
            .onChange(of: finishWorkoutSelection) {
                if finishWorkoutSelection {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        log.finishWorkout()
                    }
                    
                    restTimer.stop(cancelNotification: true)
                    
                    do {
                        try context.save()
                    } catch {
                        debugLog("Error: \(error.localizedDescription)")
                    }
                    
                    Popup.dismissLast()
                    
                    Popup.show(content: {
                        SaveTemplatePopup(log: log, workout: workout)
                    })
                    
                    activityManager.endCurrentActivity()
                }
            }
        }
    }
}

// to save as regular workout: unstructured = false, hidden = false, change name
