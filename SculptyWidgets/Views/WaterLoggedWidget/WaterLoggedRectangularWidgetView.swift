//
//  WaterLoggedRectangularWidgetView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 8/5/25.
//

import SwiftUI

struct WaterLoggedRectangularWidgetView: View {
    let entry: WaterLoggedEntry
    
    var body: some View {
        HStack(alignment: .center, spacing: .spacingS) {
            Image(systemName: "waterbottle")
                .headingText(weight: .medium)
            
            VStack(alignment: .leading, spacing: 0) {
                Text("Logged")
                    .captionText()
                
                Text("\(entry.amountLogged)\(entry.units)")
                    .bodyText()
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            
            Spacer()
        }
    }
}
