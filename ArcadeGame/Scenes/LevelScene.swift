import SpriteKit
import GameplayKit
import UIKit

final class LevelScene: SKScene, SKPhysicsContactDelegate {
    var time = GameTime()
    let world = SKNode()
    let starLayer = SKNode()
    let hud = HUDNode()

    var entities: [GKEntity] = []
    var pendingRemoval: Set<GKEntity> = []
    var systems: [UpdatableSystem] = []
    var playerEntity: PlayerEntity?
    var shieldAuraNode: SKShapeNode?
    var magnetAuraNode: SKShapeNode?

    var level: LevelData?
    var missions: [LevelMission] = []
    var playerStats = EffectivePlayerStats(
        speed: Balance.playerSpeed,
        maxHealth: Balance.playerMaxHealth,
        hasPermanentDoubleShot: false,
        hasRegenerativeShield: false
    )
    var stateMachine: GameStateMachine?
    var onPause: (() -> Void)?
    var onFinished: ((TimeInterval, LevelResult) -> Void)?
    var onLaserFired: (() -> Void)?
    var onBonusScoreEarned: ((Int, CGPoint) -> Void)?

    var elapsedTime: TimeInterval = 0
    var fireCooldown: TimeInterval = 0
    var doubleWeaponTimer: TimeInterval = 0
    var temporaryShieldTimer: TimeInterval = 0
    var coinMagnetTimer: TimeInterval = 0
    var regenShieldTimer: TimeInterval = 10.0
    var victoryDelayTimer: TimeInterval = 0
    var hasFinished = false
    var invulnerabilityTimer: TimeInterval = 0
    var worldTimeScale: TimeInterval = 1.0
    var dangerSlowMoTriggered = false
    var touchOffset: CGPoint = .zero
    var isDraggingPlayer = false

    var totalEnemiesInLevel: Int = 0
    var destroyedEnemiesCount: Int = 0
    var coinsCollectedCount: Int = 0
    var didTakeDamage: Bool = false
    var initialScore: Int = 0
    var lastDisplayedCombo: Int = 1
    var currentTrackedScore: Int = 0
    var hasDoubleWeaponStart: Bool = false

    func configure(
        level: LevelData,
        initialScore: Int,
        playerStats: EffectivePlayerStats,
        hasDoubleWeapon: Bool,
        stateMachine: GameStateMachine,
        onPause: @escaping () -> Void,
        onFinished: @escaping (TimeInterval, LevelResult) -> Void,
        onLaserFired: @escaping () -> Void
    ) {
        self.level = level
        self.missions = LevelMission.defaultMissions(for: level)
        self.initialScore = initialScore
        self.currentTrackedScore = initialScore
        self.playerStats = playerStats
        self.hasDoubleWeaponStart = hasDoubleWeapon
        self.stateMachine = stateMachine
        self.onPause = onPause
        self.onFinished = onFinished
        self.onLaserFired = onLaserFired
        self.totalEnemiesInLevel = max(1, level.totalEnemiesCount)
    }

    override func didMove(to view: SKView) {
        guard let level = level else { return }
        CollisionResolver.reset()
        backgroundColor = SKColor(red: 0.06, green: 0.08, blue: 0.14, alpha: 1.0)
        if hasDoubleWeaponStart { doubleWeaponTimer = Balance.doubleFireDuration }

        setupStarfield()
        physicsWorld.gravity = CGVector(dx: 0, dy: level.gravity)
        physicsWorld.contactDelegate = self
        world.zPosition = 1
        addChild(world)
        spawnPlayer()
        setupHUD(view: view, level: level)
        setupSystems(for: level)
        showSectorBanner(title: Balance.displayName(for: level.id))
        stateMachine?.enter(PlayingState.self)
    }

    private func setupStarfield() {
        starLayer.zPosition = -10
        addChild(starLayer)
        for _ in 0..<36 {
            let radius = CGFloat.random(in: 1.0...2.2)
            let star = SKShapeNode(circleOfRadius: radius)
            star.fillColor = SKColor.white.withAlphaComponent(CGFloat.random(in: 0.25...0.75))
            star.strokeColor = .clear
            star.position = CGPoint(
                x: CGFloat.random(in: 0...max(1, size.width)),
                y: CGFloat.random(in: 0...max(1, size.height))
            )
            star.name = radius > 1.6 ? "star_fast" : "star_slow"
            starLayer.addChild(star)
        }
    }

    private func spawnPlayer() {
        let player = PlayerEntity(position: CGPoint(x: size.width * 0.5, y: size.height * 0.20), stats: playerStats)
        self.playerEntity = player
        addEntity(player)
        guard let playerNode = player.component(ofType: SpriteComponent.self)?.node else { return }

        let shieldAura = SKShapeNode(circleOfRadius: 34)
        shieldAura.strokeColor = SKColor(red: 0.15, green: 0.65, blue: 1.0, alpha: 0.95)
        shieldAura.fillColor = SKColor(red: 0.15, green: 0.65, blue: 1.0, alpha: 0.18)
        shieldAura.lineWidth = 2.5
        shieldAura.isHidden = true
        playerNode.addChild(shieldAura)
        self.shieldAuraNode = shieldAura

        let magnetAura = SKShapeNode(circleOfRadius: 42)
        magnetAura.strokeColor = SKColor(red: 0.72, green: 0.28, blue: 1.0, alpha: 0.85)
        magnetAura.fillColor = .clear
        magnetAura.lineWidth = 1.8
        magnetAura.isHidden = true
        playerNode.addChild(magnetAura)
        self.magnetAuraNode = magnetAura
    }

    private func setupHUD(view: SKView, level: LevelData) {
        hud.zPosition = 100
        hud.setup(in: size, safeTopInset: max(44, view.safeAreaInsets.top + 12), maxHealth: playerStats.maxHealth)
        hud.updateScore(initialScore)
        hud.updateWaveProgress(levelNumber: Balance.levelNumber(from: level.id), destroyed: 0, total: totalEnemiesInLevel)
        addChild(hud)
    }

    private func setupSystems(for level: LevelData) {
        let spawnSystem = SpawnSystem(waves: level.waves, arenaSize: size) { [weak self] in self?.addEntity($0) }
        systems = [MovementSystem(), AISystem(), PlayerTrailSystem(world: world), spawnSystem]
    }

    func addEntity(_ entity: GKEntity) {
        entities.append(entity)
        if let sprite = entity.component(ofType: SpriteComponent.self)?.node {
            world.addChild(sprite)
        }
    }

    func scheduleRemoval(_ entity: GKEntity) {
        pendingRemoval.insert(entity)
    }

    func flushPendingRemovals() {
        guard !pendingRemoval.isEmpty else { return }
        for entity in pendingRemoval {
            entity.component(ofType: SpriteComponent.self)?.node.removeFromParent()
        }
        entities.removeAll { pendingRemoval.contains($0) }
        pendingRemoval.removeAll()
    }

    override func willMove(from view: SKView) {
        removeAllActions()
        world.removeAllChildren()
        entities.removeAll()
        pendingRemoval.removeAll()
        systems.removeAll()
        physicsWorld.contactDelegate = nil
        onPause = nil
        onFinished = nil
        onLaserFired = nil
        onBonusScoreEarned = nil
    }
}

extension LevelScene: PausableWorld {
    var isWorldPaused: Bool {
        get { world.isPaused }
        set { world.isPaused = newValue }
    }

    var physicsSpeed: CGFloat {
        get { physicsWorld.speed }
        set { physicsWorld.speed = newValue }
    }
}
