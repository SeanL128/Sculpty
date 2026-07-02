//
//  HomeWaterSection.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import SwiftData

struct HomeWaterSection: View {
    @Environment(\.modelContext) private var context
    
    @EnvironmentObject private var settings: CloudSettings
    
    @Query(sort: \WaterLog.date) private var waterLogs: [WaterLog]
    
    @State private var log: WaterLog?
    
    var dailyTargetUnits: String {
        return settings.units == "Metric" ? "L" : "oz"
    }
    var totalAmount: Double {
        return log?.getTotalAmount() ?? 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: .spacingS) {
            HomeSectionHeader(icon: "waterbottle", title: "Water") {
                NavigationLink {
                    WaterStats()
                } label: {
                    Image(systemName: "chart.xyaxis.line")
                        .headingImage()
                }
                .animatedButton(feedback: .selection)
                
                Button {
                    Popup.show(content: {
                        AddWaterEntryPopup(log: log ?? WaterLog())
                    })
                } label: {
                    Image(systemName: "plus")
                        .headingImage()
                }
                .animatedButton()
            }
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    NavigationLink {
                        WaterEntries(log: log ?? WaterLog())
                    } label: {
                        if log != nil,
                           !waterLogs.isEmpty {
                            HStack(alignment: .center, spacing: .spacingXS) {
                                Text("\(totalAmount.formatted())\(UnitsManager.volume)")
                                    .subheadingText(weight: .medium)
                                    .monospacedDigit()
                                
                                Image(systemName: "chevron.right")
                                    .subheadingImage(weight: .medium)
                            }
                            .textColor()
                        } else {
                            Text("---")
                                .subheadingText()
                                .secondaryColor()
                                .blinking()
                        }
                    }
                    .hapticButton(.selection)
                    
                    Text("Target: \(settings.dailyWater)\(dailyTargetUnits)")
                        .secondaryText()
                        .secondaryColor()
                        .monospacedDigit()
                    
                    Text("\((Double(settings.dailyWater) - (totalAmount / (settings.units == "Metric" ? 1000 : 1))).formatted())\(dailyTargetUnits) remaining") // swiftlint:disable:this line_length
                        .secondaryText(weight: .light)
                        .secondaryColor()
                        .monospacedDigit()
                }
                
                Spacer()
            }
            .card()
        }
        .onAppear {
            setWaterLog()
            
            updateWidgets()
        }
        .onChange(of: log?.entries) {
            do {
                try context.save()
                
                updateWidgets()
            } catch {
                debugLog("Error: \(error.localizedDescription)")
            }
        }
    }
    
    private func setWaterLog() {
        var todaysLog = waterLogs.first { log in
            Calendar.current.isDate(log.date, inSameDayAs: Date())
        }
        
        if todaysLog == nil {
            todaysLog = WaterLog()
            
            context.insert(todaysLog ?? WaterLog())
            
            do {
                try context.save()
            } catch {
                debugLog("Error: \(error.localizedDescription)")
            }
        }
        
        log = todaysLog
    }
    
    private func updateWidgets() {
        WidgetDataUpdater.shared.updateWaterWidgetData(
            amountLogged: Int(round(totalAmount / (settings.units == "Metric" ? 1000 : 1))),
            targetAmount: settings.dailyWater,
            units: dailyTargetUnits
        )
    }
}
