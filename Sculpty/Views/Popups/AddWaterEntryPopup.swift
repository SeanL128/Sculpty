//
//  AddWaterEntryPopup.swift
//  Sculpty
//
//  Created by Sean Lindsay on 3/1/26.
//

import SwiftUI
import SwiftData

struct AddWaterEntryPopup: View {
    @Environment(\.modelContext) private var context
    
    @EnvironmentObject private var settings: CloudSettings
    
    @State var log: WaterLog
    @State var entry: WaterEntry
    
    @Binding var waterAdded: Bool
    
    private let newEntry: Bool
    
    @State private var amountInput: String = ""
    @FocusState private var isAmountFocused: Bool
    
    var isValid: Bool {
        !amountInput.isEmpty
    }
    
    init(
        entry: WaterEntry = WaterEntry(amount: -1),
        log: WaterLog,
        waterAdded: Binding<Bool> = .constant(false)
    ) {
        if entry.amount == -1 {
            entry.amount = 0
            
            _amountInput = State(initialValue: "")
            
            newEntry = true
        } else {
            _amountInput = State(initialValue: "\(entry.amount.formatted())")
            
            newEntry = false
        }
        
        self.entry = entry
        self.log = log
        
        self._waterAdded = waterAdded
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: .spacingL) {
            VStack(alignment: .center, spacing: .spacingM) {
                Input(
                    title: "Amount",
                    text: $amountInput,
                    isFocused: _isAmountFocused,
                    unit: (settings.units == "Metric" ? "mL" : "oz"),
                    type: .decimalPad
                )
                .onChange(of: amountInput) {
                    amountInput = amountInput.filteredNumeric()
                }
                
                Button {
                    Popup.show(content: {
                        UnitMenuPopup(selection: $settings.units)
                    })
                } label: {
                    HStack(alignment: .center, spacing: .spacingXS) {
                        Text(settings.units == "Imperial" ? "Imperial (mi, ft, in, lbs, oz)" : "Metric (km, m, cm, kg, mL)") // swiftlint:disable:this line_length
                            .bodyText()
                        
                        Image(systemName: "chevron.up.chevron.down")
                            .captionText(weight: .medium)
                    }
                }
                .textColor()
                .animatedButton(feedback: .selection)
            }
            
            SaveButton(save: save, isValid: isValid)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                KeyboardDoneButton()
            }
        }
    }
    
    private func save() async {
        entry.amount = round(Double(amountInput) ?? 0, 2)
        
        if newEntry {
            entry.waterLog = log
            
            context.insert(entry)
        }
        
        do {
            try context.save()
            
            Toast.show("Water entry saved", "checkmark")
        } catch {
            debugLog("Error: \(error.localizedDescription)")
        }
        
        waterAdded = true
        
        Popup.dismissLast()
    }
}
