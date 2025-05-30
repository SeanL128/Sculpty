//
//  MeasurementStats.swift
//  Sculpty
//
//  Created by Sean Lindsay on 5/23/25.
//

import SwiftUI
import SwiftData
import Charts
import BRHSegmentedControl

struct MeasurementStats: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @Query private var measurements: [Measurement]
    
    @State private var selectedRangeIndex: Int = 0
    
    private var show: Bool { !data.isEmpty }
    
    @State private var type: MeasurementType?
    
    private var data: [(date: Date, value: Double)] {
        measurements
            .filter { $0.type == type }
            .map { (date: $0.date, value: $0.getConvertedMeasurement()) }
            .sorted { $0.date < $1.date }
    }
    private var units: String {
        switch type {
        case .bodyFat: return "%"
        case .weight: return UnitsManager.weight
        default: return UnitsManager.shortLength
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ColorManager.background
                    .ignoresSafeArea(edges: .all)
                
                VStack(alignment: .leading) {
                    HStack(alignment: .center) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                                .padding(.trailing, 6)
                                .font(Font.system(size: 22))
                        }
                        .textColor()
                        
                        Text("MEASUREMENT STATS")
                            .headingText(size: 32)
                            .textColor()
                        
                        Spacer()
                        
                        NavigationLink(destination: Measurements()) {
                            Image(systemName: "list.bullet.clipboard")
                                .padding(.trailing, 5)
                                .font(Font.system(size: 20))
                        }
                        .textColor()
                    }
                    .padding(.bottom)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        NavigationLink(destination: SelectMeasurement(selectedMeasurementType: $type, forStats: true)) {
                            HStack(alignment: .center) {
                                Text(type?.rawValue ?? "Select Measurement")
                                    .bodyText(size: 20, weight: .bold)
                                
                                Image(systemName: "chevron.right")
                                    .padding(.leading, -2)
                                    .font(Font.system(size: 14, weight: .bold))
                            }
                        }
                        .textColor()
                        
                        BRHSegmentedControl(
                            selectedIndex: $selectedRangeIndex,
                            labels: ["Last 7 Days", "Last 30 Days", "Last 6 Months", "Last Year", "Last 5 Years"],
                            builder: { _, label in
                                Text(label)
                                    .bodyText(size: 12)
                                    .multilineTextAlignment(.center)
                            },
                            styler: { state in
                                switch state {
                                case .none:
                                    return ColorManager.secondary
                                case .touched:
                                    return ColorManager.secondary.opacity(0.7)
                                case .selected:
                                    return ColorManager.text
                                }
                            }
                        )
                        .padding(.bottom, -8)
                        
                        if show {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 20) {
                                    // Measurement
                                    Text("MEASUREMENT")
                                        .headingText(size: 24)
                                        .textColor()
                                        .padding(.bottom, -16)
                                    
                                    LineChart(selectedRangeIndex: $selectedRangeIndex, data: data, units: units)
                                }
                            }
                            .scrollBounceBehavior(.basedOnSize, axes: [.vertical])
                            .scrollIndicators(.visible)
                            .scrollContentBackground(.hidden)
                        } else {
                            Text("No Data")
                                .bodyText(size: 18)
                                .textColor()
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
