//
//  ContentView.swift
//  103CritTracker
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: CritTrackerViewModel
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            CalculatorView(viewModel: viewModel)
                .tabItem {
                    Label("Calculator", systemImage: "function")
                }
                .tag(1)

            BuildsView(viewModel: viewModel)
                .tabItem {
                    Label("Builds", systemImage: "hammer.fill")
                }
                .tag(2)

            CompareView(viewModel: viewModel)
                .tabItem {
                    Label("Compare", systemImage: "arrow.left.and.right")
                }
                .tag(3)

            HistoryView(viewModel: viewModel)
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(4)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(5)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(6)
        }
        .tint(.critNormal)
    }
}

#Preview {
    ContentView(viewModel: CritTrackerViewModel())
}
