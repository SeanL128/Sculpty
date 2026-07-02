//
//  WaterHistory.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import SwiftData

struct WaterHistory: View {
    @Environment(\.modelContext) private var context
    
    @Query(sort: \WaterLog.date, order: .reverse) private var logs: [WaterLog]
    
    private var waterLogs: [WaterLog] {
        logs.filter { !$0.entries.isEmpty }
    }
    
    var body: some View {
        ContainerView(title: "Water History", spacing: .spacingL, lazy: true) {
            if !waterLogs.isEmpty {
                ForEach(waterLogs, id: \.id) { log in
                    WaterHistorySection(log: log)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)),
                            removal: .opacity.combined(with: .move(edge: .trailing))
                        ))
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: waterLogs.count)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: waterLogs.map { $0.entries.count })
                
                Spacer()
                    .frame(height: 0)
                
                FatSecretLink()
            } else {
                EmptyState(
                    image: "waterbottle",
                    text: "No water logged",
                    subtext: "Log your first water entry"
                )
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: waterLogs.isEmpty)
    }
}
