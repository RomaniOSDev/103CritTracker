//
//  BuildsView.swift
//  103CritTracker
//

import SwiftUI

struct BuildsView: View {
    @ObservedObject var viewModel: CritTrackerViewModel
    @State private var buildForDetail: Build?
    @State private var showNewBuild = false

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.builds.isEmpty {
                    Text("No builds yet. Add one from the calculator.")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .critGlassPanel()
                        .padding(.horizontal, 24)
                } else {
                    List {
                        ForEach(viewModel.builds) { build in
                            BuildCard(build: build)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    buildForDetail = build
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteBuild(build)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button {
                                        viewModel.duplicateBuild(build)
                                    } label: {
                                        Label("Duplicate", systemImage: "doc.on.doc")
                                    }
                                    .tint(.critNormal)
                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .critDepthBackground()
            .navigationTitle("My builds")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showNewBuild = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, Color.critNormal)
                    }
                    .accessibilityLabel("Add build")
                }
            }
            .sheet(item: $buildForDetail) { build in
                NavigationStack {
                    BuildDetailView(build: build, viewModel: viewModel)
                }
            }
            .sheet(isPresented: $showNewBuild) {
                NewBuildSheet(
                    onCreate: { name in
                        let b = Build(
                            id: UUID(),
                            name: name,
                            characterId: UUID(),
                            characterName: "Hero",
                            baseDamage: 100,
                            maxBaseDamage: 150,
                            criticalChance: 25,
                            criticalDamage: 150,
                            attackSpeed: 1.5,
                            bonusDamage: 0,
                            damageType: .physical,
                            weaponType: .sword,
                            buffs: [],
                            debuffs: []
                        )
                        viewModel.addBuild(b)
                        viewModel.selectedBuild = b
                        showNewBuild = false
                    },
                    onCancel: { showNewBuild = false }
                )
            }
        }
    }
}

struct BuildDetailView: View {
    let build: Build
    @ObservedObject var viewModel: CritTrackerViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(build.name)
                    .font(.title.bold())
                    .foregroundColor(.critNormal)

                Group {
                    detailRow("Damage type", build.damageType.rawValue)
                    detailRow("Weapon", build.weaponType.rawValue)
                    detailRow("Base damage", "\(build.baseDamage) – \(build.maxBaseDamage)")
                    detailRow("Critical chance", "\(Int(build.criticalChance))%")
                    detailRow("Critical multiplier", "\(Int(build.criticalDamage))%")
                    detailRow("Bonus damage", "\(build.bonusDamage)")
                    detailRow("Attack speed", String(format: "%.1f", build.attackSpeed))
                    detailRow("Average damage", "\(build.averageDamage)")
                    detailRow("DPS", "\(build.damagePerSecond)")
                    detailRow("Max crit", "\(build.maxPossibleDamage)")
                }
                .font(.body)
                .padding()
                .critGlassPanel()

                if !build.buffs.isEmpty || !build.debuffs.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Modifiers (saved)")
                            .foregroundColor(.critNormal)
                            .font(.subheadline.bold())
                        if !build.buffs.isEmpty {
                            Text("Buffs: \(build.buffs.count) — active +\(build.activeBuffDamageBonus) flat, +\(Int(build.activeBuffCriticalBonus))% crit")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                        if !build.debuffs.isEmpty {
                            Text("Debuffs: \(build.debuffs.count) — active −\(build.activeDebuffReduction) per hit")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                    }
                    .padding()
                    .critDangerPanel()
                }

                Button {
                    viewModel.selectedBuild = build
                    dismiss()
                } label: {
                    Text("Use in calculator")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(CritPrimaryButtonStyle())
                .padding(.top, 4)
            }
            .padding()
        }
        .critDepthBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
                    .foregroundColor(.critNormal)
            }
        }
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .foregroundColor(.white)
        }
    }
}
