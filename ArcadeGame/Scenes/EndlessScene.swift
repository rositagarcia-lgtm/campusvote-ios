import SpriteKit
import GameplayKit
import UIKit

final class EndlessScene: SKScene, SKPhysicsContactDelegate {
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

    var playerStats = EffectivePlayerStats(
        speed: Balance.playerSpeed,
        maxHealth: Balance.playerMaxHealth,
        hasPermanentDoubleShot: false,
        hasRegenerativeShield: false
    )
    var stateMachine: GameStateMachine?
    var onPause: (() -> Void)?
    var onFinished: ((Int) -> Void)?
    var onLaserFired: (() -> Void)?
    var onBonusScoreEarned: ((Int, CGPoint) -> Void)?

    var waveNumber = 1
    var lastDisplayedCombo: Int = 1
    var difficultyMultiplier: Double = 1.0
    var waveEnemiesRemaining: Int = 0
    var waveTotalEnemies: Int = 0
    var nextWaveCooldown: TimeInterval = 0

    var fireCooldown: TimeInterval = 0
    var doubleWeaponTimer: TimeInterval = 0
    var temporaryShieldTimer: TimeInterval = 0
    var coinMagnetTimer: TimeInterval = 0
    var regenShieldTimer: TimeInterval = 10.0
    var invulnerabilityTimer: TimeInterval = 0
    var worldTimeScale: TimeInterval = 1.0
    var dangerSlowMoTriggered = false
    var hasFinished = false
    var touchOffset: CGPoint = .zero
    var isDraggingPlayer = false

    func configure(
        playerStats: EffectivePlayerStats,
        stateMachine: GameStateMachine,
        onPause: @escaping () -> Void,
        onFinished: @escaping (Int) -> Void,
        onLaserFired: @escaping () -> Void
    ) {
        self.playerStats = playerStats
        self.stateMachine = stateMachine
        self.onPause = onPause
        self.onFinished = onFinished
        self.onLaserFired = onLaserFired
    }

    override func didMove(to view: SKView) {
        CollisionResolver.reset()
        backgroundColor = SKColor(red: 0.05, green: 0.06, blue: 0.12, alpha: 1.0)

        setupStarfield()
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self
        world.zPosition = 1
        addChild(world)
        spawnPlayer()
        setupHUD(view: view)
        systems = [MovementSystem(), AISystem(), PlayerTrailSystem(world: world)]

        stateMachine?.enter(PlayingState.self)
        spawnWave(number: 1)
    }

    private func setupStarfield() {
        starLayer.zPosition = -10
        addChild(starLayer)
        for _ in 0..<40 {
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

    private func setupHUD(view: SKView) {
        hud.zPosition = 100
        hud.setup(in: size, safeTopInset: max(44, view.safeAreaInsets.top + 12), maxHealth: playerStats.maxHealth)
        hud.updateScore(0)
        addChild(hud)
    }

    func spawnNextWave() {
        waveNumber += 1
        spawnWave(number: waveNumber)
    }

    func spawnWave(number: Int) {
        waveNumber = number
        difficultyMultiplier = 1.0 + Double(waveNumber) * 0.08
        let enemyCount = Int(Double(3) * difficultyMultiplier)
        let enemySpeed = Balance.enemySpeed * CGFloat(difficultyMultiplier)
        let isBossWave = waveNumber % 5 == 0

        waveTotalEnemies = enemyCount + (isBossWave ? 1 : 0)
        waveEnemiesRemaining = waveTotalEnemies
        hud.updateWaveProgress(levelNumber: waveNumber, destroyed: 0, total: waveTotalEnemies)
        showWaveBanner(wave: waveNumber, isBossWave: isBossWave)

        let topY = size.height - 115
        let horizontalMargin: CGFloat = 46
        let usableWidth = max(80, size.width - horizontalMargin * 2)

        for index in 0..<enemyCount {
            let ratio = enemyCount == 1 ? 0.5 : CGFloat(index) / CGFloat(enemyCount - 1)
            let position = CGPoint(x: horizontalMargin + ratio * usableWidth, y: topY - CGFloat(index % 2) * 34)
            let kind: EnemyType = (waveNumber >= 4 && index % 3 == 0) ? .tank : ((waveNumber >= 2 && index % 2 == 1) ? .hunter : .basic)
            let enemy = EnemyEntity(type: kind, position: position)
            enemy.component(ofType: MovementComponent.self)?.speed = enemySpeed
            addEntity(enemy)
        }

        if isBossWave {
            let boss = BossEntity(position: CGPoint(x: size.width * 0.5, y: size.height - 135), isFinal: waveNumber >= 10)
            boss.component(ofType: MovementComponent.self)?.speed = max(90, enemySpeed * 0.75)
            addEntity(boss)
        }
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

extension EndlessScene: PausableWorld {
    var isWorldPaused: Bool {
        get { world.isPaused }
        set { world.isPaused = newValue }
    }

    var physicsSpeed: CGFloat {
        get { physicsWorld.speed }
        set { physicsWorld.speed = newValue }
    }
}
