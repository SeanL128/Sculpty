//
//  PerformSet.swift
//  Sculpty
//
//  Created by Sean Lindsay on 7/9/25.
//

import SwiftUI
import ActivityKit

struct PerformSet: View {
    let workoutLog: WorkoutLog
    let exerciseLog: ExerciseLog
    let setLog: SetLog
    
    @ObservedObject private var restTimer: RestTimer
    
    @StateObject private var activityManager = WorkoutActivityManager.shared
    
    @State private var exerciseLogs: [ExerciseLog]

    private var isValid: Bool {
        if exerciseLog.exercise?.exercise?.type != nil,
           let setLogIndex = exerciseLog.setLogs.firstIndex(where: { $0.id == setLog.id }),
           exerciseLog.setLogs[setLogIndex].set != nil {
            return true
        }

        return false
    }

    private var showTextColor: Bool {
        guard exerciseLog.exercise?.exercise?.type != nil,
              let setLogIndex = exerciseLog.setLogs.firstIndex(where: { $0.id == setLog.id }),
              exerciseLog.setLogs[setLogIndex].set != nil else {
            return false
        }
        
        if setLog.completed || setLog.skipped {
            return true
        }
        
        let currentSetIndex = setLog.index
        let allSetsInExercise = exerciseLog.setLogs.sorted { $0.index < $1.index }
        
        for set in allSetsInExercise {
            if set.index < currentSetIndex {
                if !set.completed && !set.skipped {
                    return false
                }
            } else if set.index == currentSetIndex {
                return true
            }
        }
        
        return false
    }
    
    init(workoutLog: WorkoutLog, exerciseLog: ExerciseLog, setLog: SetLog, restTimer: RestTimer) {
        self.workoutLog = workoutLog
        self.exerciseLog = exerciseLog
        self.setLog = setLog
        
        self._restTimer = ObservedObject(wrappedValue: restTimer)
        
        exerciseLogs = workoutLog.exerciseLogs.sorted { $0.index < $1.index }
    }
    
    var body: some View {
        if let exercise = exerciseLog.exercise,
           let eSet = setLog.set {
            Button {
                if let exerciseLogArrayIndex = exerciseLogs.firstIndex(where: { $0.id == exerciseLog.id }),
                   let type = exerciseLog.exercise?.exercise?.type,
                   let setLogIndex = exerciseLog.setLogs.firstIndex(where: { $0.id == setLog.id }),
                   let eSet = exerciseLog.setLogs[setLogIndex].set {
                    if type == .weight {
                        Popup.show(content: {
                            EditWeightSetPopup(
                                set: eSet,
                                log: $exerciseLogs[exerciseLogArrayIndex].setLogs[setLogIndex],
                                restTime: exercise.restTime,
                                timer: restTimer
                            )
                        }, onDismiss: {
                            activityManager.updateActiveWorkout(workoutLog)
                        })
                    } else if type == .distance {
                        Popup.show(content: {
                            EditDistanceSetPopup(
                                set: eSet,
                                log: $exerciseLogs[exerciseLogArrayIndex].setLogs[setLogIndex],
                                restTime: exercise.restTime,
                                timer: restTimer
                            )
                        }, onDismiss: {
                            activityManager.updateActiveWorkout(workoutLog)
                        })
                    }
                }
            } label: {
                HStack(alignment: .center) {
                    SetView(set: eSet, setLog: setLog)
                    
                    Spacer()
                    
                    if setLog.skipped {
                        Image(systemName: "arrowshape.turn.up.right.fill")
                            .padding(.horizontal, 8)
                            .font(Font.system(size: 16))
                    }
                }
                .contentShape(Rectangle())
            }
            .foregroundStyle(showTextColor ? ColorManager.text : ColorManager.secondary)
            .disabled(!isValid)
            .animatedButton(feedback: .selection, isValid: isValid)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isValid)
            
            if setLog.index < (exerciseLog.setLogs.map({ $0.index }).max() ?? 0) {
                Divider()
                    .background(ColorManager.border)
                    .padding(.horizontal, .spacingXS)
            }
        }
    }
}
