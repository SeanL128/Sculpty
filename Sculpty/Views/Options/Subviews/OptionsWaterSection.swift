//
//  OptionsWaterSection.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct OptionsWaterSection: View {
    @EnvironmentObject private var settings: CloudSettings
    
    @FocusState private var isDailyWaterFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: .spacingS) {
            OptionsSectionHeader(title: "Water", image: "waterbottle")
            
            VStack(alignment: .leading, spacing: .spacingXS) {
                OptionsInputRow(
                    title: "Daily Water Goal",
                    unit: settings.units == "Metric" ? "L" : "oz",
                    text: $settings.dailyWaterString
                )
                .onChange(of: settings.dailyWater) {
                    guard let sharedDefaults = UserDefaults(suiteName: "group.app.sculpty.SculptyApp") else { return }
                    
                    WidgetDataUpdater.shared.updateWaterWidgetData(
                        amountLogged: sharedDefaults.integer(forKey: UserKeys.widgetWaterLogged.rawValue),
                        targetAmount: settings.dailyWater,
                        units: sharedDefaults.string(forKey: UserKeys.widgetWaterUnits.rawValue) ?? "oz"
                    )
                }
            }
            .card()
        }
        .frame(maxWidth: .infinity)
    }
}
