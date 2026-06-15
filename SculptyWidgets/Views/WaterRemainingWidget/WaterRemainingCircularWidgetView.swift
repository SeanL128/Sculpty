//
//  WaterRemainingCircularWidgetView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterRemainingCircularWidgetView: View {
    let entry: WaterRemainingEntry
    
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "target")
                .bodyText()
            
            Text("\(entry.amountRemaining)\(entry.units)")
                .bodyText(weight: .bold)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
