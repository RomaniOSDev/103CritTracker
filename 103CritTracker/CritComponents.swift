//
//  CritComponents.swift
//  103CritTracker
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Text(title)
                    .foregroundColor(.gray)
                    .font(.caption)
            }

            Text(value)
                .foregroundColor(.white)
                .font(.title2)
                .bold()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .critGlassPanel(accent: color)
    }
}

struct ResultRow: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.white)
            Spacer()
            Text(value)
                .foregroundStyle(
                    LinearGradient(
                        colors: [color, color.opacity(0.85)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .font(.title2)
                .bold()
        }
        .padding(.vertical, 4)
    }
}

struct CompareRow: View {
    let title: String
    let left: Double
    let right: Double
    var unit: String = ""
    var format: String = "%.0f"

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
                .frame(width: 100, alignment: .leading)

            Spacer()

            Text(String(format: format, left) + unit)
                .foregroundColor(left > right ? .critNormal : (left < right ? .critCritical : .white))
                .bold()

            Text("vs")
                .foregroundColor(.gray)
                .padding(.horizontal, 8)

            Text(String(format: format, right) + unit)
                .foregroundColor(right > left ? .critNormal : (right < left ? .critCritical : .white))
                .bold()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.critNormal.opacity(0.12), lineWidth: 1)
        )
    }
}

struct BuildCard: View {
    let build: Build

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(build.name)
                    .foregroundColor(.white)
                    .font(.headline)

                Spacer()

                Text(build.damageType.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.critNormal.opacity(0.35), Color.critNormal.opacity(0.12)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .foregroundColor(.critNormal)
            }

            HStack {
                VStack {
                    Text("DPS")
                        .foregroundColor(.gray)
                        .font(.caption2)
                    Text("\(build.damagePerSecond)")
                        .foregroundColor(.critNormal)
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Text("Avg")
                        .foregroundColor(.gray)
                        .font(.caption2)
                    Text("\(build.averageDamage)")
                        .foregroundColor(.critNormal)
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Text("Max crit")
                        .foregroundColor(.gray)
                        .font(.caption2)
                    Text("\(build.maxPossibleDamage)")
                        .foregroundColor(.critCritical)
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
            }

            HStack {
                Image(systemName: build.weaponType.icon)
                    .foregroundColor(.critNormal)
                    .font(.caption)

                Text(build.weaponType.rawValue)
                    .foregroundColor(.gray)
                    .font(.caption)

                Spacer()

                Text("Crit: \(Int(build.criticalChance))% / \(Int(build.criticalDamage))%")
                    .foregroundColor(.critCritical)
                    .font(.caption)
            }
        }
        .padding()
        .critGlassPanel()
    }
}

struct CombatLogCard: View {
    let log: CombatLog

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(log.buildName)
                    .foregroundColor(.white)
                    .font(.headline)

                Spacer()

                Text(log.date.formatted(date: .abbreviated, time: .shortened))
                    .foregroundColor(.gray)
                    .font(.caption)
            }

            HStack {
                let hits = log.hits
                let crits = hits.filter(\.isCritical).count
                let totalDamage = hits.reduce(0) { $0 + $1.damage }

                VStack(alignment: .leading) {
                    Text("Hits: \(hits.count)")
                        .foregroundColor(.gray)
                        .font(.caption)
                    Text("Crits: \(crits)")
                        .foregroundColor(.critCritical)
                        .font(.caption)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("Total damage")
                        .foregroundColor(.gray)
                        .font(.caption)
                    Text("\(totalDamage)")
                        .foregroundColor(.critNormal)
                        .font(.headline)
                }
            }

            if let notes = log.notes, !notes.isEmpty {
                Text(notes)
                    .foregroundColor(.gray)
                    .font(.caption)
                    .lineLimit(2)
            }
        }
        .padding()
        .critGlassPanel()
    }
}
