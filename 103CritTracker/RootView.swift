//
//  RootView.swift
//  103CritTracker
//

import SwiftUI

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var viewModel = CritTrackerViewModel()

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                ContentView(viewModel: viewModel)
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
    }
}

#Preview {
    RootView()
}
