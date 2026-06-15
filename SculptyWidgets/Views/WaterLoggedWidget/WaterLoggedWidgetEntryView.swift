//
//  WaterLoggedWidgetEntryView.swift
//  SculptyWidgetsExtension
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterLoggedWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WaterLoggedEntry
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            WaterLoggedCircularWidgetView(entry: entry)
        case .accessoryRectangular:
            WaterLoggedRectangularWidgetView(entry: entry)
        case .accessoryInline:
            WaterLoggedInlineWidgetView(entry: entry)
        default:
            WaterLoggedCircularWidgetView(entry: entry)
        }
    }
}
