//
//  WaterEntry.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import Foundation
import SwiftData

@Model
class WaterEntry: Identifiable {
    var id: UUID = UUID()
    var waterLog: WaterLog?
    
    var amount: Double = 0
    var units: String = UnitsManager.volume
    
    var date: Date = Date()
    
    init(
        waterLog: WaterLog? = nil,
        amount: Double = 0,
        units: String = UnitsManager.volume,
        date: Date = Date()
    ) {
        self.waterLog = waterLog
        
        self.amount = amount
        self.units = units
        
        self.date = date
    }
    
    init(
        id: UUID,
        waterLog: WaterLog? = nil,
        amount: Double = 0,
        units: String = UnitsManager.volume,
        date: Date = Date()
    ) {
        self.id = id
        
        self.waterLog = waterLog
        
        self.amount = amount
        self.units = units
        
        self.date = date
    }
    
    func getConvertedAmount() -> Double {
        if let from = VolumeUnit(rawValue: units.lowercased()),
           let to = VolumeUnit(rawValue: UnitsManager.volume.lowercased()) {
            return from.convert(amount, to: to)
        } else {
            return amount
        }
    }
}
