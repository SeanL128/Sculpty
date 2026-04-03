//
//  WaterEntries.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import SwiftData

struct WaterEntries: View {
    @Environment(\.modelContext) private var context
    
    @State var log: WaterLog
    
    @State private var confirmDelete: Bool = false
    @State private var entryToDelete: WaterEntry?
    
    var body: some View {
        ContainerView(title: "Water Entries", spacing: .spacingL, lazy: true) {
            if !log.entries.isEmpty {
                ForEach(log.entries.sorted { $0.date < $1.date }, id: \.id) { entry in
                    WaterEntryRow(entry: entry, log: log)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)),
                            removal: .opacity.combined(with: .move(edge: .trailing))
                        ))
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: log.entries.count)
            } else {
                EmptyState(
                    image: "waterbottle",
                    text: "No water entries logged for \(formatDate(log.date))",
                    subtext: "Log your first water entry"
                )
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: log.entries.isEmpty)
    }
}
