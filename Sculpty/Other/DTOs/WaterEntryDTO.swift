//
//  WaterEntryDTO.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/23/25.
//

import Foundation

struct WaterEntryDTO: Identifiable, Codable {
    var id: UUID
    var amount: Double
    var units: String
    var date: Date
    
    init(from model: WaterEntry) {
        self.id = model.id
        self.amount = model.amount
        self.units = model.units
        self.date = model.date
    }
    
    func toModel() -> WaterEntry {
        let entry = WaterEntry(
            id: id,
            amount: amount,
            units: units,
            date: date
        )
        
        return entry
    }
}
