//
//  CalculatorView.swift
//  103CritTracker
//

import SwiftUI

struct CalculatorView: View {
    @ObservedObject var viewModel: CritTrackerViewModel

    @State private var buildName = ""
    @State private var baseDamage = 100
    @State private var maxBaseDamage = 150
    @State private var criticalChance = 25.0
    @State private var criticalDamage = 150.0
    @State private var bonusDamage = 0
    @State private var attackSpeed = 1.5
    @State private var damageType: DamageType = .physical
    @State private var weaponType: WeaponType = .sword
    @State private var buffs: [Buff] = []
    @State private var debuffs: [Debuff] = []

    @State private var showNewBuildSheet = false
    @State private var showSimulationSheet = false
    @State private var showReminders = false

    private var draftBuild: Build {
        Build(
            id: viewModel.selectedBuild?.id ?? UUID(),
            name: buildName.isEmpty ? (viewModel.selectedBuild?.name ?? "Build") : buildName,
            characterId: viewModel.selectedBuild?.characterId ?? UUID(),
            characterName: viewModel.selectedBuild?.characterName ?? "Hero",
            baseDamage: baseDamage,
            maxBaseDamage: maxBaseDamage,
            criticalChance: criticalChance,
            criticalDamage: criticalDamage,
            attackSpeed: attackSpeed,
            bonusDamage: bonusDamage,
            damageType: damageType,
            weaponType: weaponType,
            buffs: buffs,
            debuffs: debuffs
        )
    }

    private var minDamage: Int { draftBuild.minPossibleDamage }
    private var averageDamage: Int { draftBuild.averageDamage }
    private var maxCritDamage: Int { draftBuild.maxPossibleDamage }
    private var dps: Int { draftBuild.damagePerSecond }
    private var critEfficiencyPercent: Int {
        Int((draftBuild.effectiveCriticalDamagePercent - 100) * criticalChance / 100)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerBlock
                    buildPicker
                    statsBlock
                    buffDebuffSection
                    resultsBlock
                    actionButtons
                }
                .padding(.bottom, 24)
            }
            .critDepthBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showReminders = true
                    } label: {
                        Image(systemName: "bell.badge")
                            .foregroundColor(.critNormal)
                    }
                    .accessibilityLabel("Reminders")
                }
            }
        }
        .sheet(isPresented: $showNewBuildSheet) {
            NewBuildSheet(
                onCreate: { name in
                    buildName = name
                    let newId = UUID()
                    let charId = UUID()
                    let b = Build(
                        id: newId,
                        name: name,
                        characterId: charId,
                        characterName: "Hero",
                        baseDamage: baseDamage,
                        maxBaseDamage: maxBaseDamage,
                        criticalChance: criticalChance,
                        criticalDamage: criticalDamage,
                        attackSpeed: attackSpeed,
                        bonusDamage: bonusDamage,
                        damageType: damageType,
                        weaponType: weaponType,
                        buffs: [],
                        debuffs: []
                    )
                    viewModel.addBuild(b)
                    viewModel.selectedBuild = b
                    showNewBuildSheet = false
                },
                onCancel: { showNewBuildSheet = false }
            )
        }
        .sheet(isPresented: $showSimulationSheet) {
            NavigationStack {
                SimulationView(build: draftBuild, viewModel: viewModel)
            }
        }
        .sheet(isPresented: $showReminders) {
            RemindersView()
        }
        .onAppear {
            syncFromSelection()
        }
        .onChange(of: viewModel.selectedBuild) { _ in
            syncFromSelection()
        }
    }

    private var headerBlock: some View {
        Text("Critical damage calculator")
            .font(.title2.bold())
            .foregroundStyle(
                LinearGradient(
                    colors: [.critNormal, .critNormal.opacity(0.82)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .shadow(color: Color.critNormal.opacity(0.35), radius: 8, y: 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
    }

    private var buildPicker: some View {
        Menu {
            ForEach(viewModel.builds) { build in
                Button(build.name) {
                    viewModel.selectedBuild = build
                    applyBuild(build)
                }
            }
            Button("Create new build") {
                showNewBuildSheet = true
            }
        } label: {
            HStack {
                Text(viewModel.selectedBuild?.name ?? "Select a build")
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(.critNormal)
            }
            .padding()
            .critGlassPanel(cornerRadius: CritLayout.controlRadius)
        }
        .padding(.horizontal)
    }

    private var statsBlock: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Build name")
                    .foregroundColor(.critNormal)
                    .font(.headline)
                TextField("Name", text: $buildName)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.default)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Base damage")
                    .foregroundColor(.critNormal)
                    .font(.headline)
                HStack {
                    TextField("Min", value: $baseDamage, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                        .frame(width: 100)
                    Text("-")
                        .foregroundColor(.white)
                    TextField("Max", value: $maxBaseDamage, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                        .frame(width: 100)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Critical chance")
                    .foregroundColor(.critNormal)
                    .font(.headline)
                HStack {
                    Slider(value: $criticalChance, in: 0...100, step: 1)
                        .tint(.critCritical)
                    Text("\(Int(criticalChance))%")
                        .foregroundColor(.white)
                        .frame(width: 50, alignment: .trailing)
                        .monospacedDigit()
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Critical multiplier")
                    .foregroundColor(.critNormal)
                    .font(.headline)
                HStack {
                    Slider(value: $criticalDamage, in: 100...300, step: 5)
                        .tint(.critCritical)
                    Text("\(Int(criticalDamage))%")
                        .foregroundColor(.white)
                        .frame(width: 50, alignment: .trailing)
                        .monospacedDigit()
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Bonus damage")
                    .foregroundColor(.critNormal)
                    .font(.headline)
                TextField("Bonus damage", value: $bonusDamage, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Attack speed")
                    .foregroundColor(.critNormal)
                    .font(.headline)
                HStack {
                    Slider(value: $attackSpeed, in: 0.5...5, step: 0.1)
                        .tint(.critNormal)
                    Text(String(format: "%.1f", attackSpeed))
                        .foregroundColor(.white)
                        .frame(width: 50, alignment: .trailing)
                        .monospacedDigit()
                }
            }

            HStack(spacing: 12) {
                Picker("Damage type", selection: $damageType) {
                    ForEach(DamageType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.menu)
                .tint(.critNormal)

                Spacer(minLength: 8)

                Picker("Weapon", selection: $weaponType) {
                    ForEach(WeaponType.allCases, id: \.self) { weapon in
                        Text(weapon.rawValue).tag(weapon)
                    }
                }
                .pickerStyle(.menu)
                .tint(.critNormal)
            }
        }
        .padding()
        .critGlassPanel()
        .padding(.horizontal)
    }

    private var buffDebuffSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Buffs")
                .foregroundColor(.critNormal)
                .font(.headline)

            ForEach($buffs) { $item in
                BuffRowEditor(buff: $item) {
                    buffs.removeAll { $0.id == item.id }
                }
            }

            Button {
                buffs.append(Buff(id: UUID(), name: "Buff", damageBonus: 0, criticalBonus: 0, duration: 0, isActive: true))
            } label: {
                Label("Add buff", systemImage: "plus.circle.fill")
                    .foregroundColor(.critNormal)
            }

            Text("Debuffs")
                .foregroundColor(.critCritical)
                .font(.headline)
                .padding(.top, 4)

            ForEach($debuffs) { $item in
                DebuffRowEditor(debuff: $item) {
                    debuffs.removeAll { $0.id == item.id }
                }
            }

            Button {
                debuffs.append(Debuff(id: UUID(), name: "Debuff", damageReduction: 0, duration: 0, isActive: true))
            } label: {
                Label("Add debuff", systemImage: "plus.circle.fill")
                    .foregroundColor(.critCritical)
            }

            Text("Only entries marked Active affect formulas. Debuff reduction is subtracted after each hit (flat).")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .critDangerPanel()
        .padding(.horizontal)
    }

    private var resultsBlock: some View {
        VStack(spacing: 12) {
            ResultRow(title: "Minimum damage", value: "\(minDamage)", color: .critNormal)
            ResultRow(title: "Average damage", value: "\(averageDamage)", color: .critNormal)
            ResultRow(title: "Maximum crit", value: "\(maxCritDamage)", color: .critCritical)
            ResultRow(title: "Damage per second (DPS)", value: "\(dps)", color: .critNormal)

            HStack {
                Text("Crit efficiency:")
                    .foregroundColor(.white)
                Spacer()
                Text("+\(critEfficiencyPercent)%")
                    .foregroundColor(.critCritical)
                    .bold()
            }

            if draftBuild.activeBuffDamageBonus != 0 || draftBuild.activeBuffCriticalBonus != 0 || draftBuild.activeDebuffReduction != 0 {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active modifiers (in formulas)")
                        .font(.caption)
                        .foregroundColor(.gray)
                    if draftBuild.activeBuffDamageBonus != 0 {
                        Text("Buff +\(draftBuild.activeBuffDamageBonus) flat damage")
                            .font(.caption)
                            .foregroundColor(.critNormal)
                    }
                    if draftBuild.activeBuffCriticalBonus != 0 {
                        Text("Buff +\(Int(draftBuild.activeBuffCriticalBonus))% crit multiplier")
                            .font(.caption)
                            .foregroundColor(.critNormal)
                    }
                    if draftBuild.activeDebuffReduction != 0 {
                        Text("Debuff −\(draftBuild.activeDebuffReduction) per hit")
                            .font(.caption)
                            .foregroundColor(.critCritical)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .critGlassPanel()
        .padding(.horizontal)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                showSimulationSheet = true
            } label: {
                Text("Simulation")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(CritPrimaryButtonStyle())

            Button {
                saveBuild()
            } label: {
                Text("Save build")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(CritDangerButtonStyle())
        }
        .padding(.horizontal)
    }

    private func syncFromSelection() {
        if let b = viewModel.selectedBuild {
            applyBuild(b)
        }
    }

    private func applyBuild(_ b: Build) {
        buildName = b.name
        baseDamage = b.baseDamage
        maxBaseDamage = b.maxBaseDamage
        criticalChance = b.criticalChance
        criticalDamage = b.criticalDamage
        bonusDamage = b.bonusDamage
        attackSpeed = b.attackSpeed
        damageType = b.damageType
        weaponType = b.weaponType
        buffs = b.buffs
        debuffs = b.debuffs
    }

    private func saveBuild() {
        let name = buildName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = name.isEmpty ? (viewModel.selectedBuild?.name ?? "Build") : name
        var b = draftBuild
        b.name = finalName
        if let existing = viewModel.selectedBuild, viewModel.builds.contains(where: { $0.id == existing.id }) {
            b.id = existing.id
            b.characterId = existing.characterId
            b.characterName = existing.characterName
            viewModel.updateBuild(b)
            viewModel.selectedBuild = b
        } else {
            b.id = UUID()
            viewModel.addBuild(b)
            viewModel.selectedBuild = b
        }
    }
}

private struct BuffRowEditor: View {
    @Binding var buff: Buff
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Name", text: $buff.name)
                    .textFieldStyle(.roundedBorder)
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                }
            }
            HStack(spacing: 8) {
                Text("+Flat")
                    .foregroundColor(.critNormal)
                    .font(.caption)
                TextField("0", value: $buff.damageBonus, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .frame(width: 56)
                Text("+Crit %")
                    .foregroundColor(.critCritical)
                    .font(.caption)
                TextField("0", value: $buff.criticalBonus, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.decimalPad)
                    .frame(width: 56)
            }
            HStack {
                Text("Duration (s)")
                    .foregroundColor(.gray)
                    .font(.caption)
                TextField("0", value: $buff.duration, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .frame(width: 64)
                Spacer()
                Toggle(isOn: $buff.isActive) {
                    Text("Active")
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .tint(.critNormal)
            }
        }
        .padding(10)
        .critInsetTile(accent: .critNormal)
    }
}

private struct DebuffRowEditor: View {
    @Binding var debuff: Debuff
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Name", text: $debuff.name)
                    .textFieldStyle(.roundedBorder)
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                }
            }
            HStack {
                Text("−Damage / hit")
                    .foregroundColor(.critCritical)
                    .font(.caption)
                TextField("0", value: $debuff.damageReduction, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .frame(width: 64)
                Text("Duration (s)")
                    .foregroundColor(.gray)
                    .font(.caption)
                TextField("0", value: $debuff.duration, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .frame(width: 56)
                Spacer()
                Toggle(isOn: $debuff.isActive) {
                    Text("Active")
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .tint(.critNormal)
            }
        }
        .padding(10)
        .critInsetTile(accent: .critCritical)
    }
}

struct NewBuildSheet: View {
    var onCreate: (String) -> Void
    var onCancel: () -> Void

    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Build name", text: $name)
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("New build")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        onCreate(trimmed.isEmpty ? "New build" : trimmed)
                    }
                }
            }
        }
        .critDepthBackground()
    }
}
