//
//  VolumeUnit.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import Foundation

enum VolumeUnit: String, CaseIterable {
    case oz
    case ml
    
    var toMlFactor: Double {
        return self == .oz ? 29.5735 : 1.0
    }
    
    var fromMlFactor: Double {
        return self == .oz ? 0.033814 : 1.0
    }
    
    func convert(_ value: Double, to unit: VolumeUnit) -> Double {
        if self.rawValue == unit.rawValue { return value }
        
        let mlValue = value * self.toMlFactor
        return round(mlValue * unit.fromMlFactor, 2)
    }
}
