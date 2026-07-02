//
//  SaveTemplatePopup.swift
//  Sculpty
//
//  Created by Sean Lindsay on 2/28/26.
//

import SwiftUI
import SwiftData

struct SaveTemplatePopup: View {
    @Environment(\.modelContext) private var context
    let log: WorkoutLog
    let workout: Workout
    
    @State private var workoutName: String = "New Workout"
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .center, spacing: .spacingM) {
            VStack(alignment: .center, spacing: .spacingXS) {
                Text("Save Workout Routine?")
                    .subheadingText()
                
                Text("This will allow you to use this workout as a template for future use")
                    .bodyText()
                    .secondaryColor()
            }
            
            TextField("Workout Name", text: $workoutName)
                .focused($isFocused)
                .textFieldStyle(
                    UnderlinedTextFieldStyle(
                        isFocused: Binding(
                            get: { isFocused },
                            set: { isFocused = $0 }
                        ),
                        text: $workoutName
                    )
                )
            
            HStack(alignment: .center, spacing: .spacingS) {
                Button {
                    Popup.dismissLast()
                    Popup.show(content: {
                        WorkoutSummaryPopup(log: log)
                    })
                } label: {
                    Text("Dismiss")
                        .bodyText()
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .textColor()
                .animatedButton(feedback: .selection)
                
                Divider()
                    .frame(width: 1, height: 24)
                    .background(ColorManager.border)
                
                Button {
                    workout.name = workoutName.isEmpty ? "New Workout" : workoutName
                    
                    var index = -1
                    
                    do {
                        index = (try context.fetch(FetchDescriptor<Workout>()).filter { !$0.unstructured }.map { $0.index }.max() ?? -1) + 1 // swiftlint:disable:this line_length
                    } catch {
                        debugLog(error.localizedDescription)
                        
                        return
                    }
                    
                    workout.index = index
                    
                    workout.unstructured = false
                    workout.hidden = false
                    
                    try? context.save()
                    
                    Popup.dismissLast()
                    
                    Popup.show(content: {
                        WorkoutSummaryPopup(log: log)
                    })
                } label: {
                    Text("Save Template")
                        .bodyText(weight: .bold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .textColor()
                .animatedButton(feedback: .success)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
