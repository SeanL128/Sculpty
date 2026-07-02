//
//  WaterRemainingWidgetEntryView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterRemainingWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WaterRemainingEntry
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            WaterRemainingCircularWidgetView(entry: entry)
        case .accessoryRectangular:
            WaterRemainingRectangularWidgetView(entry: entry)
        case .accessoryInline:
            WaterRemainingInlineWidgetView(entry: entry)
        default:
            WaterRemainingCircularWidgetView(entry: entry)
        }
    }
}
