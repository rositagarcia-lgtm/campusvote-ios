import SpriteKit
import GameplayKit

final class GameDirector: WorldContextProviding {

    struct RoundSummary {
        let score: Int
        let bestScore: Int
        let didWin: Bool
        let nextLevelTitle: String
        let isNewRecord: Bool
        let result: LevelResult?
    }

    let sceneManager: SceneManager
    let stateMachine: GameStateMachine
    let saveManager: SaveManager
    let audioService: AudioService
    let hapticsService: HapticsService

    var currentScore: Int = 0
    var runStartScore: Int = 0
    var comboMultiplier: Int = 1
    var currentLevelID: String = Balance.initialLevelID
    var isPlayingEndless: Bool = false
    var tookDamageThisRun: Bool = false
    var upgradesOpenedFromGameOver: Bool = false
    var lastRoundSummary: RoundSummary?

    var pausableWorld: PausableWorld? {
        sceneManager.currentScene as? PausableWorld
    }

    init(
        view: SKView,
        saveManager: SaveManager = SaveManager(),
        audioService: AudioService = AudioService(),
        hapticsService: HapticsService = .shared
    ) {
        self.sceneManager = SceneManager(view: view)
        self.stateMachine = GameStateMachine()
        self.saveManager = saveManager
        self.audioService = audioService
        self.hapticsService = hapticsService

        ServiceLocator.shared.register(saveManager, for: SaveManaging.self)
        ServiceLocator.shared.register(audioService, for: AudioServicing.self)

        self.sceneManager.delegate = self
        self.stateMachine.setWorldContext(self)
        bindCollisionCallbacks()
    }

    func start() {
        stateMachine.enter(MenuState.self)
        audioService.startBackgroundMusic()
        presentMenu()
    }

    func presentMenu() {
        let maxNum = max(3, Balance.levelNumber(from: saveManager.unlockedLevelID))
        var starsMap: [String: Int] = [:]
        for num in 1...maxNum {
            let id = Balance.levelID(for: num)
            starsMap[id] = saveManager.stars(for: id)
        }

        sceneManager.presentMainMenu(
            bestScore: saveManager.loadHighScore(),
            coins: saveManager.coins,
            unlockedLevelID: saveManager.unlockedLevelID,
            selectedLevelID: currentLevelID,
            starsByLevel: starsMap,
            dailyChallenge: saveManager.currentDailyChallenge(),
            dailyProgress: saveManager.dailyChallengeProgress(),
            dailyClaimed: saveManager.isDailyChallengeClaimed()
        )
    }

    func updateDailyChallenge(for objective: String, progress: Int? = nil, increment: Int = 0) {
        let challenge = saveManager.currentDailyChallenge()
        guard challenge.objective == objective else { return }

        if let progress = progress {
            saveManager.setDailyChallengeProgress(progress)
        } else if increment > 0 {
            saveManager.advanceDailyChallengeProgress(by: increment)
        }
    }

    func awardPoints(_ basePoints: Int, at position: CGPoint) {
        let earned = basePoints * comboMultiplier
        currentScore += earned
        comboMultiplier = min(Balance.maxComboMultiplier, comboMultiplier + 1)
        updateDailyChallenge(for: "Alcanza combo x8", progress: comboMultiplier)

        if let levelScene = sceneManager.currentScene as? LevelScene {
            levelScene.refreshHUDScore(currentScore, combo: comboMultiplier)
            levelScene.showFloatingText("+\(earned)", color: .white, at: position)
        } else if let endlessScene = sceneManager.currentScene as? EndlessScene {
            endlessScene.refreshHUDScore(currentScore, combo: comboMultiplier)
            endlessScene.showFloatingText("+\(earned)", color: .white, at: position)
        }
    }

    func startLevel(id: String, keepRunProgress: Bool) {
        if !keepRunProgress {
            currentScore = 0
            comboMultiplier = 1
        }
        runStartScore = currentScore

        let levelData = (try? LevelLoader.load(levelId: id)) ?? WaveLevelBuilder.build(id: id)

        audioService.play(.levelStarted)
        stateMachine.enter(PlayingState.self)
        sceneManager.presentLevel(
            levelData,
            initialScore: currentScore,
            playerStats: saveManager.effectivePlayerStats(),
            hasDoubleWeapon: keepRunProgress,
            stateMachine: stateMachine
        )

        if let levelScene = sceneManager.currentScene as? LevelScene {
            levelScene.onBonusScoreEarned = { [weak self] points, pos in
                self?.awardPoints(points, at: pos)
            }
        }
    }

    private func bindCollisionCallbacks() {
        CollisionResolver.onScoreEarned = { [weak self] basePoints, position in
            self?.awardPoints(basePoints, at: position)
        }

        CollisionResolver.onCoinCollected = { [weak self] in
            self?.audioService.play(.coinCollected)
            self?.hapticsService.coinCollected()
            (self?.sceneManager.currentScene as? LevelScene)?.recordCoinCollected()
            self?.updateDailyChallenge(for: "Recoge 100 monedas", increment: 1)
        }

        CollisionResolver.onEnemyDestroyed = { [weak self] position in
            self?.hapticsService.impact(.rigid)
            self?.updateDailyChallenge(for: "Destruye 50 drones", increment: 1)
            if let levelScene = self?.sceneManager.currentScene as? LevelScene {
                levelScene.spawnEnemyExplosion(at: position)
            } else if let endlessScene = self?.sceneManager.currentScene as? EndlessScene {
                endlessScene.spawnEnemyExplosion(at: position)
            }
        }

        CollisionResolver.onPowerUpCollected = { [weak self] kind, position in
            self?.audioService.play(.coinCollected)
            self?.hapticsService.impact(.medium)
            if let levelScene = self?.sceneManager.currentScene as? LevelScene {
                levelScene.activatePowerUp(kind, at: position)
            } else if let endlessScene = self?.sceneManager.currentScene as? EndlessScene {
                endlessScene.activatePowerUp(kind, at: position)
            }
        }

        CollisionResolver.onPlayerDamaged = { [weak self] in
            guard let self = self else { return }
            self.tookDamageThisRun = true
            self.comboMultiplier = 1
            self.audioService.play(.playerDamaged)
            self.hapticsService.playerDamaged()
            if let levelScene = self.sceneManager.currentScene as? LevelScene {
                levelScene.refreshHUDScore(self.currentScore, combo: self.comboMultiplier)
            } else if let endlessScene = self.sceneManager.currentScene as? EndlessScene {
                endlessScene.refreshHUDScore(self.currentScore, combo: self.comboMultiplier)
            }
        }
    }
}
