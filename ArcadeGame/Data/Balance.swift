import Foundation
import CoreGraphics

enum Balance {
    
    static let initialLevelID = "level_01"
    static let sceneTransitionDuration: TimeInterval = 0.28
    static let preferredFPS = 120

    static func levelNumber(from levelID: String) -> Int {
        let digits = levelID.filter { $0.isNumber }
        return max(1, Int(digits) ?? 1)
    }

    static func levelID(for number: Int) -> String {
        String(format: "level_%02d", max(1, number))
    }

    static func displayName(for levelID: String) -> String {
        "NIVEL \(levelNumber(from: levelID))"
    }

    static func nextLevelID(after currentID: String) -> String {
        levelID(for: levelNumber(from: currentID) + 1)
    }

    static let playerMaxHealth = 3
    static let playerHardCapHealth = 5
    static let invulnerabilityDuration: TimeInterval = 1.35
    static let dangerHealthThreshold = 1
    static let levelCompletionBonus = 150
    static let scorePerSecondRemaining = 5
    static let coinScore = 15
    static let enemyKillScore = 30
    static let powerUpScore = 40
    static let maxComboMultiplier = 8
    static let reviveCoinCost = 250
    static let playerTextureName = "player"
    static let enemyTextureName = "enemy"
    static let coinTextureName = "coin"
    static let projectileTextureName = "projectile"
    static let powerUpWeaponTextureName = "powerup_weapon"
    static let powerUpShieldTextureName = "powerup_shield"
    static let playerSize = CGSize(width: 32, height: 46)
    static let enemySize = CGSize(width: 36, height: 36)
    static let coinSize = CGSize(width: 22, height: 22)
    static let projectileSize = CGSize(width: 6, height: 20)
    static let powerUpSize = CGSize(width: 26, height: 26)
    static let coinRadius: CGFloat = 11
    static let playerSpeed: CGFloat = 285
    static let enemyBasicSpeed: CGFloat = 105
    static let enemySpeed: CGFloat = enemyBasicSpeed
    static let projectileSpeed: CGFloat = 820
    static let powerUpFallSpeed: CGFloat = 105
    static let fireInterval: TimeInterval = 0.18
    static let enemyMaxHealth = 2
    static let playerDamage = 1
    static let enemyDamage = 1
    static let projectileDamage = 1
    static let powerUpDropChance: Double = 0.16
    static let doubleFireDuration: TimeInterval = 8.0
    static let temporaryShieldDuration: TimeInterval = 5.0
    static let coinMagnetDuration: TimeInterval = 7.0
    static let regenShieldInterval: TimeInterval = 12.0
    static let enemyDetectionRadius: CGFloat = 240
    static let enemyPatrolDirection = CGVector(dx: 1, dy: -0.25)
    static let backgroundMusicName = "background_music"
    static let backgroundMusicExtension = "mp3"
    static let infiniteLoops = -1
    static let menuSelectionSound = "menu_tap"
    static let levelStartedSound = "level_start"
    static let levelCompletedSound = "level_complete"
    static let coinCollectedSound = "coin"
    static let playerDamagedSound = "damage"
    static let levelFailedSound = "game_over"
    static let laserSound = "laser"
}
