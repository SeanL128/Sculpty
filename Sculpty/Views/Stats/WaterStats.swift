//
//  WaterStats.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import SwiftData

struct WaterStats: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @Query private var waterLogs: [WaterLog]
    
    @State private var selectedRangeIndex: Int = 0
    
    private var show: Bool { !waterLogs.compactMap { $0.entries }.isEmpty }
    
    private var waterData: [(date: Date, value: Double)] {
        waterLogs
            .map { (date: Calendar.current.startOfDay(for: $0.date), value: $0.getTotalAmount()) }
            .filter { $0.value > 0 }
            .sorted { $0.date < $1.date }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ColorManager.background
                    .ignoresSafeArea(edges: .all)
                
                VStack(alignment: .leading, spacing: .spacingXS) {
                    ContainerViewHeader(
                        title: "Water",
                        trailingItems: {
                            NavigationLink {
                                WaterHistory()
                            } label: {
                                Image(systemName: "list.bullet.clipboard")
                                    .pageTitleImage()
                            }
                            .textColor()
                            .animatedButton(feedback: .selection)
                        }
                    )
                    
                    VStack(alignment: .leading, spacing: .spacingL) {
                        ChartDateRangeControl(selectedRangeIndex: $selectedRangeIndex)
                        
                        if show {
                            ScrollView {
                                VStack(alignment: .leading, spacing: .spacingL) {
                                    // Water
                                    VStack(alignment: .leading, spacing: .spacingXS) {
                                        Text("WATER")
                                            .subheadingText()
                                            .textColor()
                                        
                                        LineChart(
                                            selectedRangeIndex: $selectedRangeIndex,
                                            data: waterData,
                                            units: UnitsManager.volume,
                                            showTime: false
                                        )
                                    }
                                }
                            }
                            .scrollBounceBehavior(.basedOnSize, axes: [.vertical])
                            .scrollIndicators(.hidden)
                            .scrollContentBackground(.hidden)
                        } else {
                            EmptyState(
                                image: "waterbottle",
                                text: "No water entries logged",
                                subtext: "Log your first water entry"
                            )
                        }
                    }
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: show)
                    
                    Spacer()
                }
                .padding(.top, .spacingM)
                .padding(.bottom, .spacingXS)
                .padding(.horizontal, .spacingL)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
