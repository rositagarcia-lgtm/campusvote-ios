import Foundation
import CoreGraphics

final class SaveManager: SaveManaging {
    private enum Keys {
        static let highScore = "game.highScore"
        static let coins = "game.coins"
        static let upgrades = "game.playerUpgrades"
        static let levelStars = "game.levelStars"
        static let unlockedLevel = "game.unlockedLevel"
        static let musicEnabled = "game.musicEnabled"
        static let sfxEnabled = "game.sfxEnabled"
        static let hapticsEnabled = "game.hapticsEnabled"
        static let dailySeed = "game.dailyChallenge.seed"
        static let dailyProgress = "game.dailyChallenge.progress"
        static let dailyClaimed = "game.dailyChallenge.claimed"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Keys.highScore: 0,
            Keys.coins: 0,
            Keys.unlockedLevel: Balance.initialLevelID,
            Keys.musicEnabled: true,
            Keys.sfxEnabled: true,
            Keys.hapticsEnabled: true,
            Keys.dailySeed: -1,
            Keys.dailyProgress: 0,
            Keys.dailyClaimed: false
        ])
    }

    private func syncDailyChallengeState(for date: Date = Date()) {
        let currentSeed = DailyChallenge.daySeed(for: date)
        let savedSeed = defaults.integer(forKey: Keys.dailySeed)
        if savedSeed != currentSeed {
            defaults.set(currentSeed, forKey: Keys.dailySeed)
            defaults.set(0, forKey: Keys.dailyProgress)
            defaults.set(false, forKey: Keys.dailyClaimed)
        }
    }

    func currentDailyChallenge(for date: Date = Date()) -> DailyChallenge {
        syncDailyChallengeState(for: date)
        return DailyChallenge.generate(for: date)
    }

    func dailyChallengeProgress(for date: Date = Date()) -> Int {
        syncDailyChallengeState(for: date)
        return defaults.integer(forKey: Keys.dailyProgress)
    }

    func isDailyChallengeClaimed(for date: Date = Date()) -> Bool {
        syncDailyChallengeState(for: date)
        return defaults.bool(forKey: Keys.dailyClaimed)
    }

    func setDailyChallengeProgress(_ value: Int, for date: Date = Date()) {
        syncDailyChallengeState(for: date)
        let challenge = DailyChallenge.generate(for: date)
        let clamped = min(challenge.targetCount, max(0, value))
        if clamped > defaults.integer(forKey: Keys.dailyProgress) {
            defaults.set(clamped, forKey: Keys.dailyProgress)
        }
    }

    func advanceDailyChallengeProgress(by delta: Int, for date: Date = Date()) {
        guard delta > 0 else { return }
        syncDailyChallengeState(for: date)
        let challenge = DailyChallenge.generate(for: date)
        let next = min(challenge.targetCount, defaults.integer(forKey: Keys.dailyProgress) + delta)
        defaults.set(next, forKey: Keys.dailyProgress)
    }

    @discardableResult
    func claimDailyChallengeReward(for date: Date = Date()) -> Bool {
        syncDailyChallengeState(for: date)
        let challenge = DailyChallenge.generate(for: date)
        let progress = defaults.integer(forKey: Keys.dailyProgress)
        let claimed = defaults.bool(forKey: Keys.dailyClaimed)
        guard !claimed, progress >= challenge.targetCount else { return false }

        defaults.set(true, forKey: Keys.dailyClaimed)
        addCoins(challenge.reward)
        return true
    }

    // MARK: - Puntuación, Estrellas y Niveles

    var highScore: Int {
        defaults.integer(forKey: Keys.highScore)
    }

    var unlockedLevelID: String {
        get { defaults.string(forKey: Keys.unlockedLevel) ?? Balance.initialLevelID }
        set { defaults.set(newValue, forKey: Keys.unlockedLevel) }
    }

    func saveHighScore(_ score: Int) {
        guard score > highScore else { return }
        defaults.set(score, forKey: Keys.highScore)
    }

    func loadHighScore() -> Int {
        highScore
    }

    func unlockLevel(_ levelID: String) {
        unlockedLevelID = levelID
    }

    func isLevelUnlocked(_ levelID: String) -> Bool {
        levelID == Balance.initialLevelID || levelID <= unlockedLevelID
    }

    func stars(for levelID: String) -> Int {
        let dict = defaults.dictionary(forKey: Keys.levelStars) as? [String: Int] ?? [:]
        return min(3, max(0, dict[levelID] ?? 0))
    }

    func saveStars(_ stars: Int, for levelID: String) {
        let clamped = min(3, max(0, stars))
        var dict = defaults.dictionary(forKey: Keys.levelStars) as? [String: Int] ?? [:]
        if clamped > (dict[levelID] ?? 0) {
            dict[levelID] = clamped
            defaults.set(dict, forKey: Keys.levelStars)
        }
    }

    // MARK: - Monedas y Upgrades Persistentes

    var coins: Int {
        defaults.integer(forKey: Keys.coins)
    }

    func addCoins(_ amount: Int) {
        guard amount > 0 else { return }
        defaults.set(coins + amount, forKey: Keys.coins)
    }

    private func persistUpgrades(_ value: PlayerUpgrades) {
        if let encoded = try? JSONEncoder().encode(value) {
            defaults.set(encoded, forKey: Keys.upgrades)
        }
    }

    var upgrades: PlayerUpgrades {
        get {
            guard let data = defaults.data(forKey: Keys.upgrades),
                  var decoded = try? JSONDecoder().decode(PlayerUpgrades.self, from: data) else {
                return PlayerUpgrades()
            }
            let maxAllowedBonus = max(0, Balance.playerHardCapHealth - Balance.playerMaxHealth)
            if decoded.maxHealthBonus > maxAllowedBonus {
                decoded.maxHealthBonus = maxAllowedBonus
                persistUpgrades(decoded)
            }
            return decoded
        }
        set {
            persistUpgrades(newValue)
        }
    }

    @discardableResult
    func purchase(_ upgrade: UpgradeType) -> Bool {
        var current = upgrades
        guard !current.isMaxed(upgrade), coins >= upgrade.cost else { return false }

        switch upgrade {
        case .speedBoost:
            current.speedMultiplier = (current.speedMultiplier * 1.1 * 100).rounded() / 100
        case .maxHealth:
            let maxAllowedBonus = max(0, Balance.playerHardCapHealth - Balance.playerMaxHealth)
            guard current.maxHealthBonus < maxAllowedBonus else { return false }
            current.maxHealthBonus += 1
        case .permanentDoubleShot:
            current.hasPermanentDoubleShot = true
        case .regenerativeShield:
            current.hasRegenerativeShield = true
        }

        defaults.set(coins - upgrade.cost, forKey: Keys.coins)
        upgrades = current
        return true
    }

    func effectivePlayerStats() -> EffectivePlayerStats {
        let current = upgrades
        let cappedHealth = min(
            Balance.playerHardCapHealth,
            max(1, Balance.playerMaxHealth + current.maxHealthBonus)
        )
        return EffectivePlayerStats(
            speed: Balance.playerSpeed * CGFloat(current.speedMultiplier),
            maxHealth: cappedHealth,
            hasPermanentDoubleShot: current.hasPermanentDoubleShot,
            hasRegenerativeShield: current.hasRegenerativeShield
        )
    }

    // MARK: - Preferencias

    var isMusicEnabled: Bool {
        get { defaults.bool(forKey: Keys.musicEnabled) }
        set { defaults.set(newValue, forKey: Keys.musicEnabled) }
    }

    var areSoundEffectsEnabled: Bool {
        get { defaults.bool(forKey: Keys.sfxEnabled) }
        set { defaults.set(newValue, forKey: Keys.sfxEnabled) }
    }

    var isHapticsEnabled: Bool {
        get { defaults.bool(forKey: Keys.hapticsEnabled) }
        set { defaults.set(newValue, forKey: Keys.hapticsEnabled) }
    }
}
