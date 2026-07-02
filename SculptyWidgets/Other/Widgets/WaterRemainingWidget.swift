//
//  WaterRemainingWidget.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import WidgetKit

struct WaterRemainingWidget: Widget {
    let kind: String = "WaterRemainingWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WaterRemainingProvider()) { entry in
            WaterRemainingWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Water Remaining")
        .description("See how much water you have left today")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}
