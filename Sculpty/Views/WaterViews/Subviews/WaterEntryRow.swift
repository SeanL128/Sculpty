//
//  WaterEntryRow.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import SwiftData

struct WaterEntryRow: View {
    @Environment(\.modelContext) private var context
    
    let entry: WaterEntry
    let log: WaterLog
    
    @State private var confirmDelete: Bool = false
    @State private var entryToDelete: WaterEntry?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: .spacingL) {
                Text("\(entry.amount.formatted())\(entry.units)")
                    .bodyText(weight: .regular)
                    .textColor()
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                Button {
                    Popup.show(content: {
                        AddWaterEntryPopup(entry: entry, log: log)
                    })
                } label: {
                    Image(systemName: "pencil")
                        .bodyText(weight: .regular)
                }
                .textColor()
                .animatedButton()
                
                Button {
                    entryToDelete = entry
                    
                    Popup.show(content: {
                        ConfirmationPopup(
                            selection: $confirmDelete,
                            promptText: "Delete \(entry.amount.formatted())\(entry.units) entry?",
                            resultText: "This cannot be undone.",
                            cancelText: "Cancel",
                            confirmText: "Delete"
                        )
                    })
                } label: {
                    Image(systemName: "xmark")
                        .bodyText(weight: .regular)
                }
                .textColor()
                .animatedButton(feedback: .warning)
                .onChange(of: confirmDelete) {
                    if confirmDelete,
                       let entry = entryToDelete {
                        log.entries.removeAll(where: { $0.id == entry.id })
                        context.delete(entry)
                        
                        do {
                            try context.save()
                            
                            Toast.show("\(entry.amount)\(entry.units) entry deleted", "trash")
                        } catch {
                            debugLog("Error: \(error.localizedDescription)")
                        }
                        
                        confirmDelete = false
                        entryToDelete = nil
                    }
                }
            }
            
            Text(formatTime(entry.date))
                .captionText()
                .secondaryColor()
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }
}
