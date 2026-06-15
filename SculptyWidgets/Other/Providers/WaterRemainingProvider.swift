//
//  WaterRemainingProvider.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import WidgetKit

struct WaterRemainingProvider: TimelineProvider {
    func placeholder(in context: Context) -> WaterRemainingEntry {
        WaterRemainingEntry(date: Date(), amountRemaining: 49, units: "oz")
    }
    
    func getSnapshot(in context: Context, completion: @escaping (WaterRemainingEntry) -> ()) {
        let entry = WaterRemainingEntry(date: Date(), amountRemaining: 49, units: "oz")
        
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let entry = getCurrentRemainingWater()
        let timeline = Timeline(entries: [entry], policy: .after(Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()))
        
        completion(timeline)
    }
    
    private func getCurrentRemainingWater() -> WaterRemainingEntry {
        guard let sharedDefaults = UserDefaults(suiteName: "group.app.sculpty.SculptyApp") else {
            return WaterRemainingEntry(date: Date(), amountRemaining: 100, units: "oz")
        }
        
        let amountLogged = sharedDefaults.integer(forKey: UserKeys.widgetWaterLogged.rawValue)
        let targetAmount = sharedDefaults.integer(forKey: UserKeys.widgetWaterTarget.rawValue)
        let units = sharedDefaults.string(forKey: UserKeys.widgetWaterUnits.rawValue) ?? "oz"
        
        let actualTarget = targetAmount > 0 ? targetAmount : 2200
        let amountRemaining = max(0, actualTarget - amountLogged)
        
        return WaterRemainingEntry(
            date: Date(),
            amountRemaining: amountRemaining,
            units: units
        )
    }
}
