//
//  WaterLogDTO.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import Foundation

struct WaterLogDTO: Identifiable, Codable {
    var id: UUID
    var date: Date
    var entries: [WaterEntryDTO]
    
    init(from model: WaterLog) {
        self.id = model.id
        self.date = model.date
        self.entries = model.entries.map { WaterEntryDTO(from: $0) }
    }
    
    func toModel() -> WaterLog {
        let log = WaterLog(
            date: date,
            entries: entries.map { $0.toModel() }
        )
        log.id = id
        return log
    }
}
