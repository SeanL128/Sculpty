//
//  WaterLoggedInlineWidgetView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterLoggedInlineWidgetView: View {
    let entry: WaterLoggedEntry
    
    var body: some View {
        HStack(spacing: .spacingXS) {
            Image(systemName: "waterbottle")
                .secondaryText()
            
            Text("\(entry.amountLogged)\(entry.units) logged")
                .secondaryText(weight: .medium)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
