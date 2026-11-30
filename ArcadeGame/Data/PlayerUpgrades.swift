import Foundation
import CoreGraphics

enum UpgradeType: String, CaseIterable {
    case speedBoost
    case maxHealth
    case permanentDoubleShot
    case regenerativeShield

    var title: String {
        switch self {
        case .speedBoost:          return "Velocidad +10%"
        case .maxHealth:           return "Vida máxima +1"
        case .permanentDoubleShot: return "Disparo doble perm."
        case .regenerativeShield:  return "Escudo regenerativo"
        }
    }

    var cost: Int {
        switch self {
        case .speedBoost:          return 500
        case .maxHealth:           return 1000
        case .permanentDoubleShot: return 2000
        case .regenerativeShield:  return 3000
        }
    }

    func cost(for upgrades: PlayerUpgrades) -> Int {
        switch self {
        case .speedBoost:
            let steps = max(0, Int(round((upgrades.speedMultiplier - 1.0) / 0.1)))
            return Int(Double(cost) * pow(1.35, Double(steps)))
        case .maxHealth:
            return Int(Double(cost) * pow(1.5, Double(max(0, upgrades.maxHealthBonus))))
        case .permanentDoubleShot, .regenerativeShield:
            return cost
        }
    }
}

struct PlayerUpgrades: Codable, Equatable {
    var speedMultiplier: Double = 1.0
    var maxHealthBonus: Int = 0
    var hasPermanentDoubleShot: Bool = false
    var hasRegenerativeShield: Bool = false

    private var maxAllowedHealthBonus: Int {
        max(0, Balance.playerHardCapHealth - Balance.playerMaxHealth)
    }

    func isMaxed(_ type: UpgradeType) -> Bool {
        switch type {
        case .speedBoost:          return speedMultiplier >= 1.499
        case .maxHealth:           return maxHealthBonus >= maxAllowedHealthBonus
        case .permanentDoubleShot: return hasPermanentDoubleShot
        case .regenerativeShield:  return hasRegenerativeShield
        }
    }

    func levelLabel(for type: UpgradeType) -> String {
        switch type {
        case .speedBoost:
            let pct = min(50, Int(round((speedMultiplier - 1.0) * 100)))
            return "+\(pct)%"
        case .maxHealth:
            let clampedBonus = min(maxHealthBonus, maxAllowedHealthBonus)
            return "+\(clampedBonus) HP"
        case .permanentDoubleShot:
            return hasPermanentDoubleShot ? "ACTIVO" : "BLOQ."
        case .regenerativeShield:
            return hasRegenerativeShield ? "ACTIVO" : "BLOQ."
        }
    }
}

struct EffectivePlayerStats {
    let speed: CGFloat
    let maxHealth: Int
    let hasPermanentDoubleShot: Bool
    let hasRegenerativeShield: Bool
}
