//
//  WaterLoggedCircularWidgetView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterLoggedCircularWidgetView: View {
    let entry: WaterLoggedEntry
    
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "waterbottle")
                .bodyText()
            
            Text("\(entry.amountLogged)\(entry.units)")
                .bodyText(weight: .bold)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
