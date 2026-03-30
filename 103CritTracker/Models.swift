//
//  Models.swift
//  103CritTracker
//

import Foundation

enum DamageType: String, CaseIterable, Codable {
    case physical = "Physical"
    case magical = "Magical"
    case fire = "Fire"
    case ice = "Ice"
    case lightning = "Lightning"
    case poison = "Poison"
    case holy = "Holy"
    case shadow = "Shadow"

    var icon: String {
        switch self {
        case .physical: return "shield.fill"
        case .magical: return "wand.and.stars"
        case .fire: return "flame.fill"
        case .ice: return "snowflake"
        case .lightning: return "bolt.fill"
        case .poison: return "drop.fill"
        case .holy: return "sun.max.fill"
        case .shadow: return "moon.fill"
        }
    }
}

enum WeaponType: String, CaseIterable, Codable {
    case sword = "Sword"
    case axe = "Axe"
    case dagger = "Dagger"
    case bow = "Bow"
    case staff = "Staff"
    case wand = "Wand"
    case twoHanded = "Two-handed"
    case fist = "Fists"

    var icon: String {
        switch self {
        case .sword: return "shield.lefthalf.filled"
        case .axe: return "hammer.fill"
        case .dagger: return "triangle.fill"
        case .bow: return "scope"
        case .staff: return "wand.and.stars"
        case .wand: return "sparkles"
        case .twoHanded: return "hammer.fill"
        case .fist: return "hand.raised.fill"
        }
    }
}

struct Character: Identifiable, Codable {
    let id: UUID
    var name: String
    var level: Int
    var className: String
    var isFavorite: Bool
    var builds: [Build]
    var createdAt: Date
}

struct Build: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var characterId: UUID
    var characterName: String

    var baseDamage: Int
    var maxBaseDamage: Int
    var criticalChance: Double
    var criticalDamage: Double
    var attackSpeed: Double

    var bonusDamage: Int
    var damageType: DamageType
    var weaponType: WeaponType

    var buffs: [Buff]
    var debuffs: [Debuff]
}

extension Build {
    /// Sum of `damageBonus` from buffs with `isActive == true`.
    var activeBuffDamageBonus: Int {
        buffs.filter(\.isActive).reduce(0) { $0 + $1.damageBonus }
    }

    /// Added to `criticalDamage` % (e.g. +10 means +10% on the crit multiplier stat).
    var activeBuffCriticalBonus: Double {
        buffs.filter(\.isActive).reduce(0) { $0 + $1.criticalBonus }
    }

    /// Flat damage subtracted after each hit from active debuffs.
    var activeDebuffReduction: Int {
        debuffs.filter(\.isActive).reduce(0) { $0 + $1.damageReduction }
    }

    var effectiveFlatBonus: Int {
        bonusDamage + activeBuffDamageBonus
    }

    var effectiveCriticalDamagePercent: Double {
        criticalDamage + activeBuffCriticalBonus
    }

    var averageDamage: Int {
        let avgBase = (baseDamage + maxBaseDamage) / 2
        let totalBase = avgBase + effectiveFlatBonus
        let critMultiplier = 1 + (effectiveCriticalDamagePercent / 100)
        let avgCritBonus = (criticalChance / 100) * (critMultiplier - 1)
        let raw = Double(totalBase) * (1 + avgCritBonus)
        return max(0, Int(raw) - activeDebuffReduction)
    }

    var maxPossibleDamage: Int {
        let maxBase = maxBaseDamage + effectiveFlatBonus
        let critMultiplier = 1 + (effectiveCriticalDamagePercent / 100)
        let raw = Double(maxBase) * critMultiplier
        return max(0, Int(raw) - activeDebuffReduction)
    }

    var minPossibleDamage: Int {
        let minBase = baseDamage + effectiveFlatBonus
        return max(0, minBase - activeDebuffReduction)
    }

    var damagePerSecond: Int {
        Int(Double(averageDamage) * attackSpeed)
    }

    var criticalHitDamage: Int {
        let avgBase = (baseDamage + maxBaseDamage) / 2
        let totalBase = avgBase + effectiveFlatBonus
        let critMultiplier = 1 + (effectiveCriticalDamagePercent / 100)
        let raw = Double(totalBase) * critMultiplier
        return max(0, Int(raw) - activeDebuffReduction)
    }

    /// One random hit using the same rules as the simulator (buffs/debuffs applied).
    func rollHit(at date: Date = Date()) -> Hit {
        let isCritical = Double.random(in: 0...1) < criticalChance / 100
        let damageRange = maxBaseDamage - baseDamage
        var rollBase = baseDamage
        if damageRange > 0 {
            rollBase += Int.random(in: 0...damageRange)
        }
        let totalBase = rollBase + effectiveFlatBonus
        let raw: Int
        if isCritical {
            raw = Int(Double(totalBase) * (1 + effectiveCriticalDamagePercent / 100))
        } else {
            raw = totalBase
        }
        let finalDamage = max(0, raw - activeDebuffReduction)
        return Hit(id: UUID(), damage: finalDamage, isCritical: isCritical, timestamp: date)
    }
}

struct Buff: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var damageBonus: Int
    var criticalBonus: Double
    var duration: Int
    var isActive: Bool
}

struct Debuff: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var damageReduction: Int
    var duration: Int
    var isActive: Bool
}

struct CombatLog: Identifiable, Codable {
    let id: UUID
    let date: Date
    var buildId: UUID
    var buildName: String
    var hits: [Hit]
    var notes: String?
}

struct Hit: Identifiable, Codable {
    let id: UUID
    var damage: Int
    var isCritical: Bool
    var timestamp: Date
}
