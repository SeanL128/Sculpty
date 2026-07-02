//
//  WaterHistorySection.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI

struct WaterHistorySection: View {
    let log: WaterLog
    
    @State private var open: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: .spacingXS) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center) {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            open.toggle()
                        }
                    } label: {
                        HStack(alignment: .center, spacing: .spacingS) {
                            Text(formatDate(log.date))
                                .subheadingText()
                                .multilineTextAlignment(.leading)
                            
                            Image(systemName: "chevron.down")
                                .subheadingImage(weight: .medium)
                                .rotationEffect(.degrees(open ? -180 : 0))
                        }
                    }
                    .animatedButton(feedback: .selection)
                    .textColor()
                    
                    Spacer()
                    
                    Button {
                        Popup.show(content: {
                            AddWaterEntryPopup(log: log)
                        })
                    } label: {
                        Image(systemName: "plus")
                            .bodyText()
                    }
                    .animatedButton()
                }
                
                Text("\(Int(log.getTotalAmount()))\(UnitsManager.volume)")
                    .bodyText(weight: .regular)
                    .secondaryColor()
                    .monospacedDigit()
            }
            .padding(.bottom, open ? .spacingXS : 0)
            
            if open {
                VStack(alignment: .leading, spacing: .listSpacing) {
                    ForEach(log.entries.sorted { $0.date < $1.date }, id: \.id) { entry in
                        WaterEntryRow(
                            entry: entry,
                            log: log
                        )
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)),
                            removal: .opacity.combined(with: .move(edge: .bottom))
                        ))
                    }
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: log.entries)
                }
            }
        }
        .padding(.bottom, open ? 0 : -.listSpacing)
    }
}
