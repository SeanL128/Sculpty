//
//  WaterLoggedProvider.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import WidgetKit

struct WaterLoggedProvider: TimelineProvider {
    func placeholder(in context: Context) -> WaterLoggedEntry {
        WaterLoggedEntry(date: Date(), amountLogged: 51, units: "oz")
    }
    
    func getSnapshot(in context: Context, completion: @escaping (WaterLoggedEntry) -> ()) {
        let entry = WaterLoggedEntry(date: Date(), amountLogged: 51, units: "oz")
        
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let entry = getCurrentLoggedCalories()
        let timeline = Timeline(entries: [entry], policy: .after(Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()))
        
        completion(timeline)
    }
    
    private func getCurrentLoggedCalories() -> WaterLoggedEntry {
        guard let sharedDefaults = UserDefaults(suiteName: "group.app.sculpty.SculptyApp") else {
            return WaterLoggedEntry(date: Date(), amountLogged: 0, units: "oz")
        }
        
        let amountLogged = sharedDefaults.integer(forKey: UserKeys.widgetWaterLogged.rawValue)
        let units = sharedDefaults.string(forKey: UserKeys.widgetWaterUnits.rawValue) ?? "oz"
        
        return WaterLoggedEntry(date: Date(), amountLogged: amountLogged, units: units)
    }
}
