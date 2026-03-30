//
//  CompareView.swift
//  103CritTracker
//

import SwiftUI

struct CompareView: View {
    @ObservedObject var viewModel: CritTrackerViewModel
    @State private var leftBuild: Build?
    @State private var rightBuild: Build?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Compare builds")
                        .font(.title2.bold())
                        .foregroundColor(.critNormal)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 12) {
                        Menu {
                            ForEach(viewModel.builds) { build in
                                Button(build.name) { leftBuild = build }
                            }
                        } label: {
                            Text(leftBuild?.name ?? "Select build")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundColor(.white)
                                .critGlassPanel(cornerRadius: CritLayout.controlRadius)
                        }

                        Text("VS")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.critCritical, .critCritical.opacity(0.75)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .fontWeight(.bold)
                            .shadow(color: Color.critCritical.opacity(0.45), radius: 6, y: 2)

                        Menu {
                            ForEach(viewModel.builds) { build in
                                Button(build.name) { rightBuild = build }
                            }
                        } label: {
                            Text(rightBuild?.name ?? "Select build")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundColor(.white)
                                .critGlassPanel(cornerRadius: CritLayout.controlRadius)
                        }
                    }
                    .padding(.horizontal)

                    VStack(spacing: 8) {
                        CompareRow(
                            title: "Avg damage",
                            left: Double(leftBuild?.averageDamage ?? 0),
                            right: Double(rightBuild?.averageDamage ?? 0)
                        )
                        CompareRow(
                            title: "Max crit",
                            left: Double(leftBuild?.maxPossibleDamage ?? 0),
                            right: Double(rightBuild?.maxPossibleDamage ?? 0)
                        )
                        CompareRow(
                            title: "DPS",
                            left: Double(leftBuild?.damagePerSecond ?? 0),
                            right: Double(rightBuild?.damagePerSecond ?? 0)
                        )
                        CompareRow(
                            title: "Crit chance",
                            left: leftBuild?.criticalChance ?? 0,
                            right: rightBuild?.criticalChance ?? 0,
                            unit: "%"
                        )
                        CompareRow(
                            title: "Multiplier",
                            left: leftBuild?.criticalDamage ?? 0,
                            right: rightBuild?.criticalDamage ?? 0,
                            unit: "%"
                        )
                        CompareRow(
                            title: "Atk speed",
                            left: leftBuild?.attackSpeed ?? 0,
                            right: rightBuild?.attackSpeed ?? 0,
                            format: "%.1f"
                        )
                    }
                    .padding()
                    .critGlassPanel()
                    .padding(.horizontal)

                    winnerBlock
                }
                .padding(.vertical)
            }
            .critDepthBackground()
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if leftBuild == nil { leftBuild = viewModel.builds.first }
                if rightBuild == nil { rightBuild = viewModel.builds.dropFirst().first ?? viewModel.builds.first }
            }
        }
    }

    @ViewBuilder
    private var winnerBlock: some View {
        if let left = leftBuild, let right = rightBuild {
            let leftDPS = left.damagePerSecond
            let rightDPS = right.damagePerSecond

            VStack(spacing: 8) {
                if leftDPS > rightDPS {
                    Text("🏆 \(left.name) wins!")
                        .foregroundColor(.critNormal)
                        .font(.title3)
                    Text("+\(percentMore(winner: leftDPS, loser: rightDPS))% more DPS")
                        .foregroundColor(.white)
                } else if rightDPS > leftDPS {
                    Text("🏆 \(right.name) wins!")
                        .foregroundColor(.critNormal)
                        .font(.title3)
                    Text("+\(percentMore(winner: rightDPS, loser: leftDPS))% more DPS")
                        .foregroundColor(.white)
                } else {
                    Text("🤝 Tie!")
                        .foregroundColor(.critNormal)
                        .font(.title3)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .critGlassPanel(accent: .critNormal)
            .padding(.horizontal)
        }
    }

    private func percentMore(winner: Int, loser: Int) -> Int {
        guard loser > 0 else { return 0 }
        return Int(Double(winner - loser) / Double(loser) * 100)
    }
}
