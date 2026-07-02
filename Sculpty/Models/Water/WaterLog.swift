//
//  WaterLog.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import Foundation
import SwiftData

@Model
class WaterLog: Identifiable {
    var id: UUID = UUID()
    
    var date: Date = Date()
    @Relationship(deleteRule: .cascade, inverse: \WaterEntry.waterLog) private var _entries: [WaterEntry]? = []
    
    var entries: [WaterEntry] {
        get { _entries ?? [] }
        set { _entries = newValue.isEmpty ? nil : newValue }
    }
    
    init(date: Date = Date(), entries: [WaterEntry] = []) {
        self.date = date
        self.entries = entries
    }
    
    func getTotalAmount() -> Double {
        return round(entries.reduce(0) { $0 + $1.getConvertedAmount() }, 2)
    }
}
