//
//  WaterRemainingRectangularWidgetView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterRemainingRectangularWidgetView: View {
    let entry: WaterRemainingEntry
    
    var body: some View {
        HStack(alignment: .center, spacing: .spacingS) {
            Image(systemName: "target")
                .headingText(weight: .medium)
            
            VStack(alignment: .leading, spacing: 0) {
                Text("Remaining")
                    .captionText()
                
                Text("\(entry.amountRemaining)\(entry.units)")
                    .bodyText()
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            
            Spacer()
        }
    }
}
