//
//  WorkoutList.swift
//  Sculpty
//
//  Created by Sean Lindsay on 2/24/25.
//

import SwiftUI
import SwiftData

struct WorkoutList: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @Query(
        filter: #Predicate<Workout> { $0.index >= 0 && !$0.hidden },
        sort: \Workout.index
    ) private var workouts: [Workout]
    
    @Binding var workoutToStart: WorkoutLog?
    
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    
    @State private var editing: Bool = false
    
    var filteredWorkouts: [Workout] {
        return workouts.search(searchText, by: \.name)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ColorManager.background
                    .ignoresSafeArea(edges: .all)
                
                VStack(alignment: .leading, spacing: .spacingXS) {
                    ContainerViewHeader(
                        title: "Workouts",
                        showBackButton: true,
                        trailingItems: {
                            if searchText.isEmpty {
                                Button {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        editing.toggle()
                                    }
                                } label: {
                                    Image(systemName: "chevron.up.chevron.down")
                                        .bodyText()
                                }
                                .foregroundStyle(editing ? Color.accentColor : ColorManager.text)
                                .animatedButton()
                                .animation(.easeInOut(duration: 0.3), value: editing)
                            }
                            
                            NavigationLink {
                                PageRenderer(page: .exerciseList)
                            } label: {
                                Image(systemName: "figure.run")
                                    .pageTitleImage()
                            }
                            .textColor()
                            .animatedButton(feedback: .selection)
                            
                            NavigationLink {
                                PageRenderer(page: .upsertWorkout)
                            } label: {
                                Image(systemName: "plus")
                                    .pageTitleImage()
                            }
                            .textColor()
                            .animatedButton()
                        }
                    )
                    
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: .spacingL) {
                            HStack(alignment: .center, spacing: 12) {
                                TextField("Search Workouts", text: $searchText)
                                    .focused($isSearchFocused)
                                    .textFieldStyle(
                                        UnderlinedTextFieldStyle(
                                            isFocused: Binding<Bool>(
                                                get: { isSearchFocused },
                                                set: { isSearchFocused = $0 }
                                            ),
                                            text: $searchText)
                                    )
                                
                                Button {
                                    searchText = ""
                                } label: {
                                    Image(systemName: "xmark")
                                        .secondaryText()
                                }
                                .foregroundStyle(searchText.isEmpty ? ColorManager.secondary : ColorManager.text)
                                .disabled(searchText.isEmpty)
                                .animatedButton(isValid: !searchText.isEmpty)
                            }
                            .padding(.bottom, .spacingXS)
                            
                            if filteredWorkouts.isEmpty {
                                EmptyState(
                                    image: "magnifyingglass",
                                    text: "No workouts found",
                                    subtext: workouts.isEmpty ? "Press the + to create one" : "Try adjusting your search" // swiftlint:disable:this line_length
                                )
                            } else {
                                VStack(alignment: .leading, spacing: .listSpacing) {
                                    ForEach(filteredWorkouts, id: \.id) { workout in
                                        WorkoutListRow(
                                            workout: workout,
                                            workouts: workouts,
                                            workoutToStart: $workoutToStart,
                                            editing: editing
                                        )
                                        .transition(.asymmetric(
                                            insertion: .opacity.combined(with: .move(edge: .leading)),
                                            removal: .opacity.combined(with: .move(edge: .trailing))
                                        ))
                                    }
                                }
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: filteredWorkouts.count)
                            }
                            
                            Spacer()
                        }
                    }
                    .scrollBounceBehavior(.basedOnSize, axes: [.vertical])
                    .scrollIndicators(.hidden)
                    .scrollContentBackground(.hidden)
                    
                    Spacer()
                    
                    HStack(alignment: .center, spacing: .spacingL) {
                        Text("Unstructured Workout")
                            .bodyText()
                        
                        Spacer()
                        
                        Button {
                            let workout = Workout(
                                index: Int.max,
                                name: "\(formatDateNoYear(Date())) Workout",
                                unstructured: true,
                                hidden: true
                            )
                            
                            context.insert(workout)
                            
                            try? context.save()
                            
                            let log = WorkoutLog(workout: workout)
                            context.insert(log)
                            
                            try? context.save()
                            
                            workoutToStart = log
                            
                            dismiss()
                        } label: {
                            Image(systemName: "play.fill")
                                .bodyText(weight: .regular)
                        }
                        .animatedButton()
                    }
                }
                .padding(.vertical, .spacingM)
                .padding(.horizontal, .spacingL)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: searchText)
    }
}
