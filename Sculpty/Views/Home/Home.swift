//
//  Home.swift
//  Sculpty
//
//  Created by Sean Lindsay on 2/15/25.
//

import SwiftUI

struct Home: View {
    var body: some View {
        ContainerView(title: "Home", spacing: .spacingXL, showBackButton: false, trailingItems: {
            NavigationLink {
                Options()
            } label: {
                Image(systemName: "gear")
                    .pageTitleImage()
            }
            .textColor()
            .animatedButton(feedback: .selection)
        }) {
            // MARK: Workout Section
            HomeWorkoutSection()

            // MARK: Calories Section
            HomeCaloriesSection()

            // MARK: Measurement Section
            HomeMeasurementSection()
            
            // MARK: Water Section
            HomeWaterSection()
        }
    }
}
