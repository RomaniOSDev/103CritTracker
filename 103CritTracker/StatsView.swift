//
//  StatsView.swift
//  103CritTracker
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: CritTrackerViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(
                            title: "Total builds",
                            value: "\(viewModel.builds.count)",
                            icon: "hammer.fill",
                            color: .critNormal
                        )
                        StatCard(
                            title: "Total tests",
                            value: "\(viewModel.combatLogs.count)",
                            icon: "chart.bar.fill",
                            color: .critNormal
                        )
                        StatCard(
                            title: "Average DPS",
                            value: "\(viewModel.averageDPS)",
                            icon: "speedometer",
                            color: .critNormal
                        )
                        StatCard(
                            title: "Max crit",
                            value: "\(viewModel.maxCritRecord)",
                            icon: "star.fill",
                            color: .critCritical
                        )
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Top builds by DPS")
                            .foregroundColor(.critNormal)
                            .font(.headline)

                        ForEach(viewModel.topBuilds.prefix(5)) { build in
                            HStack {
                                Text(build.name)
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(build.damagePerSecond) DPS")
                                    .foregroundColor(.critNormal)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .critGlassPanel()
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("DPS distribution")
                            .foregroundColor(.critNormal)
                            .font(.headline)

                        if viewModel.builds.isEmpty {
                            Text("Add builds to see the chart.")
                                .foregroundColor(.gray)
                        } else {
                            Chart(viewModel.builds) { build in
                                BarMark(
                                    x: .value("Build", build.name),
                                    y: .value("DPS", build.damagePerSecond)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.critNormal, Color.critNormal.opacity(0.45)],
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                )
                            }
                            .frame(height: 200)
                        }
                    }
                    .padding()
                    .critGlassPanel()
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .critDepthBackground()
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
