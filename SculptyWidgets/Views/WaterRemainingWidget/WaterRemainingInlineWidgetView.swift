//
//  WaterRemainingInlineWidgetView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterRemainingInlineWidgetView: View {
    let entry: WaterRemainingEntry
    
    var body: some View {
        HStack(spacing: .spacingXS) {
            Image(systemName: "target")
                .secondaryText()
            
            Text("\(entry.amountRemaining)\(entry.units) remaining")
                .secondaryText(weight: .medium)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
