//
//  CritTrackerViewModel.swift
//  103CritTracker
//

import Combine
import Foundation

@MainActor
final class CritTrackerViewModel: ObservableObject {
    @Published var builds: [Build] = []
    @Published var combatLogs: [CombatLog] = []
    @Published var selectedBuild: Build?

    var averageDPS: Int {
        guard !builds.isEmpty else { return 0 }
        return builds.reduce(0) { $0 + $1.damagePerSecond } / builds.count
    }

    var maxCritRecord: Int {
        builds.map { $0.maxPossibleDamage }.max() ?? 0
    }

    var topBuilds: [Build] {
        builds.sorted { $0.damagePerSecond > $1.damagePerSecond }
    }

    func addBuild(_ build: Build) {
        builds.append(build)
        saveToUserDefaults()
    }

    func updateBuild(_ build: Build) {
        if let index = builds.firstIndex(where: { $0.id == build.id }) {
            builds[index] = build
            saveToUserDefaults()
        }
    }

    func deleteBuild(_ build: Build) {
        builds.removeAll { $0.id == build.id }
        if selectedBuild?.id == build.id {
            selectedBuild = nil
        }
        saveToUserDefaults()
    }

    func duplicateBuild(_ build: Build) {
        var newBuild = build
        newBuild.id = UUID()
        newBuild.name = "\(build.name) (copy)"
        builds.append(newBuild)
        saveToUserDefaults()
    }

    func addCombatLog(_ log: CombatLog) {
        combatLogs.append(log)
        saveToUserDefaults()
    }

    func deleteLog(_ log: CombatLog) {
        combatLogs.removeAll { $0.id == log.id }
        saveToUserDefaults()
    }

    func simulateHits(build: Build, count: Int) -> [Hit] {
        (0..<count).map { _ in build.rollHit() }
    }

    func buildStatistics(_ buildId: UUID) -> (totalHits: Int, crits: Int, avgDamage: Int, maxDamage: Int) {
        let logs = combatLogs.filter { $0.buildId == buildId }
        let allHits = logs.flatMap(\.hits)

        let totalHits = allHits.count
        let crits = allHits.filter(\.isCritical).count
        let avgDamage = totalHits > 0 ? allHits.reduce(0) { $0 + $1.damage } / totalHits : 0
        let maxDamage = allHits.map(\.damage).max() ?? 0

        return (totalHits, crits, avgDamage, maxDamage)
    }

    private let buildsKey = "crittracker_builds"
    private let logsKey = "crittracker_logs"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(builds) {
            UserDefaults.standard.set(encoded, forKey: buildsKey)
        }
        if let encoded = try? JSONEncoder().encode(combatLogs) {
            UserDefaults.standard.set(encoded, forKey: logsKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: buildsKey),
           let decoded = try? JSONDecoder().decode([Build].self, from: data) {
            builds = decoded
        }

        if let data = UserDefaults.standard.data(forKey: logsKey),
           let decoded = try? JSONDecoder().decode([CombatLog].self, from: data) {
            combatLogs = decoded
        }

        if builds.isEmpty {
            loadDemoData()
        }

        if selectedBuild == nil {
            selectedBuild = builds.first
        }
    }

    private func loadDemoData() {
        let cid1 = UUID()
        let cid2 = UUID()
        let build1 = Build(
            id: UUID(),
            name: "Knight Slayer",
            characterId: cid1,
            characterName: "Arthas",
            baseDamage: 150,
            maxBaseDamage: 200,
            criticalChance: 25,
            criticalDamage: 150,
            attackSpeed: 1.5,
            bonusDamage: 50,
            damageType: .physical,
            weaponType: .sword,
            buffs: [],
            debuffs: []
        )

        let build2 = Build(
            id: UUID(),
            name: "Arcane Destroyer",
            characterId: cid2,
            characterName: "Jaina",
            baseDamage: 100,
            maxBaseDamage: 180,
            criticalChance: 30,
            criticalDamage: 175,
            attackSpeed: 1.2,
            bonusDamage: 80,
            damageType: .fire,
            weaponType: .staff,
            buffs: [],
            debuffs: []
        )

        builds = [build1, build2]
        saveToUserDefaults()
    }
}
