//
//  SimulationView.swift
//  103CritTracker
//

import SwiftUI

struct SimulationView: View {
    let build: Build
    @ObservedObject var viewModel: CritTrackerViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var hitCount = 20
    @State private var simulationHits: [Hit] = []
    @State private var damageDistribution: [Int: Int] = [:]

    private var criticalCount: Int { simulationHits.filter(\.isCritical).count }
    private var totalDamage: Int { simulationHits.reduce(0) { $0 + $1.damage } }
    private var averageDamageSim: Int {
        guard !simulationHits.isEmpty else { return 0 }
        return totalDamage / simulationHits.count
    }
    private var maxDamageSim: Int { simulationHits.map(\.damage).max() ?? 0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Combat simulation")
                    .font(.title2.bold())
                    .foregroundColor(.critNormal)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 12) {
                    HStack {
                        Text("Number of hits")
                            .foregroundColor(.white)
                        Spacer()
                        Stepper("\(hitCount)", value: $hitCount, in: 1...100)
                            .foregroundColor(.critNormal)
                    }

                    HStack {
                        Text("Base damage")
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(build.baseDamage)-\(build.maxBaseDamage)")
                            .foregroundColor(.critNormal)
                    }

                    HStack {
                        Text("Critical chance")
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(Int(build.criticalChance))%")
                            .foregroundColor(.critCritical)
                    }

                    HStack {
                        Text("Critical multiplier")
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(Int(build.criticalDamage))%")
                            .foregroundColor(.critCritical)
                    }

                    if build.activeBuffDamageBonus != 0 || build.activeBuffCriticalBonus != 0 || build.activeDebuffReduction != 0 {
                        Divider().background(Color.critNormal.opacity(0.3))
                        HStack {
                            Text("Effective flat bonus")
                                .foregroundColor(.gray)
                                .font(.caption)
                            Spacer()
                            Text("\(build.effectiveFlatBonus)")
                                .foregroundColor(.critNormal)
                                .font(.caption)
                        }
                        HStack {
                            Text("Effective crit multiplier")
                                .foregroundColor(.gray)
                                .font(.caption)
                            Spacer()
                            Text("\(Int(build.effectiveCriticalDamagePercent))%")
                                .foregroundColor(.critCritical)
                                .font(.caption)
                        }
                        HStack {
                            Text("Debuff reduction / hit")
                                .foregroundColor(.gray)
                                .font(.caption)
                            Spacer()
                            Text("−\(build.activeDebuffReduction)")
                                .foregroundColor(.critCritical)
                                .font(.caption)
                        }
                    }
                }
                .padding()
                .critGlassPanel()

                Button {
                    simulateHits()
                } label: {
                    Text("Run simulation")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(CritDangerButtonStyle())

                if !simulationHits.isEmpty {
                    resultsSection
                    histogramSection
                    Button {
                        saveLog()
                    } label: {
                        Text("Save to history")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(CritMutedOutlineButtonStyle())
                }
            }
            .padding()
        }
        .critDepthBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close") { dismiss() }
                    .foregroundColor(.critNormal)
            }
        }
    }

    private var resultsSection: some View {
        VStack(spacing: 12) {
            Text("Simulation results")
                .foregroundColor(.critNormal)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack {
                Text("Total hits:")
                    .foregroundColor(.white)
                Spacer()
                Text("\(simulationHits.count)")
                    .foregroundColor(.critNormal)
            }

            HStack {
                Text("Critical hits:")
                    .foregroundColor(.white)
                Spacer()
                Text("\(criticalCount)")
                    .foregroundColor(.critCritical)
            }

            HStack {
                Text("Total damage:")
                    .foregroundColor(.white)
                Spacer()
                Text("\(totalDamage)")
                    .foregroundColor(.critNormal)
            }

            HStack {
                Text("Average damage:")
                    .foregroundColor(.white)
                Spacer()
                Text("\(averageDamageSim)")
                    .foregroundColor(.critNormal)
            }

            HStack {
                Text("Maximum damage:")
                    .foregroundColor(.white)
                Spacer()
                Text("\(maxDamageSim)")
                    .foregroundColor(.critCritical)
            }
        }
        .padding()
        .critGlassPanel()
    }

    private var histogramSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Damage distribution")
                .foregroundColor(.critNormal)
                .font(.headline)

            let maxBarCount = damageDistribution.values.max() ?? 1

            ForEach(damageDistribution.keys.sorted(), id: \.self) { damage in
                HStack(alignment: .center) {
                    Text("\(damage)")
                        .foregroundColor(.white)
                        .frame(width: 60, alignment: .leading)
                        .font(.caption.monospacedDigit())

                    let count = damageDistribution[damage] ?? 0
                    let barWidth = CGFloat(count) / CGFloat(maxBarCount) * 200

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: count > 0
                                    ? [Color.critCritical, Color.critCritical.opacity(0.65)]
                                    : [Color.critNormal.opacity(0.25), Color.critNormal.opacity(0.12)],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: max(4, barWidth), height: 20)
                        .shadow(color: count > 0 ? Color.critCritical.opacity(0.35) : .clear, radius: 4, y: 1)

                    Text("\(count)")
                        .foregroundColor(.gray)
                        .font(.caption)
                }
            }
        }
        .padding()
        .critGlassPanel()
    }

    private func simulateHits() {
        let hits = viewModel.simulateHits(build: build, count: hitCount)
        simulationHits = hits

        var dist: [Int: Int] = [:]
        for h in hits {
            dist[h.damage, default: 0] += 1
        }
        damageDistribution = dist
    }

    private func saveLog() {
        let log = CombatLog(
            id: UUID(),
            date: Date(),
            buildId: build.id,
            buildName: build.name,
            hits: simulationHits,
            notes: historyModifierNote(for: build)
        )
        viewModel.addCombatLog(log)
    }

    private func historyModifierNote(for build: Build) -> String? {
        guard !build.buffs.isEmpty || !build.debuffs.isEmpty else { return nil }
        var parts: [String] = []
        if !build.buffs.isEmpty {
            parts.append("Buffs: \(build.buffs.count) (active flat +\(build.activeBuffDamageBonus), +\(Int(build.activeBuffCriticalBonus))% crit)")
        }
        if !build.debuffs.isEmpty {
            parts.append("Debuffs: \(build.debuffs.count) (−\(build.activeDebuffReduction) per hit when active)")
        }
        return parts.joined(separator: " · ")
    }
}
