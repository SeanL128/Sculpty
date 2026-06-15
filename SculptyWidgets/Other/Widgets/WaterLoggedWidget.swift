//
//  WaterLoggedWidget.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import WidgetKit

struct WaterLoggedWidget: Widget {
    let kind: String = "WaterLoggedWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WaterLoggedProvider()) { entry in
            WaterLoggedWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Water Logged")
        .description("See how much water you've logged today")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}
