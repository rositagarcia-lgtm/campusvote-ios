import SpriteKit
import GameplayKit

final class BossEntity: GKEntity {
    private(set) var phase: Int = 1
    let isFinal: Bool

    private let healthFillNode: SKShapeNode
    private let barWidth: CGFloat = 68
    private var shootCooldown: TimeInterval = 1.2
    private var chargeCooldown: TimeInterval = 2.4
    private var isCharging: Bool = false
    private var homeY: CGFloat

    init(position: CGPoint, isFinal: Bool = false) {
        self.isFinal = isFinal
        self.homeY = position.y

        let fill = SKShapeNode(rectOf: CGSize(width: 68, height: 6), cornerRadius: 3)
        fill.fillColor = SKColor(red: 1.0, green: 0.80, blue: 0.15, alpha: 1.0)
        fill.strokeColor = .clear
        self.healthFillNode = fill

        super.init()

        let base = Balance.enemySize
        let bossSize = CGSize(width: base.width * 2.2, height: base.height * 2.2)
        let maxHP = isFinal ? 48 : 32

        let sprite = SpriteComponent(
            textureNamed: Balance.enemyTextureName,
            size: bossSize,
            position: position
        )
        sprite.node.color = SKColor(red: 1.0, green: 0.80, blue: 0.15, alpha: 1.0)
        sprite.node.colorBlendFactor = 0.70
        addComponent(sprite)

        addComponent(MovementComponent(speed: Balance.enemyBasicSpeed * 0.75, direction: CGVector(dx: 1, dy: 0)))
        addComponent(HealthComponent(maxHealth: maxHP))
        addComponent(
            HitboxComponent(
                node: sprite.node,
                category: .enemy,
                contact: .player,
                collision: .ground,
                affectedByGravity: false
            )
        )

        setupHealthBar(on: sprite.node, bossHeight: bossSize.height)
        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }

    var scoreReward: Int {
        isFinal ? Balance.enemyKillScore * 20 : Balance.enemyKillScore * 12
    }

    private func setupHealthBar(on parent: SKSpriteNode, bossHeight: CGFloat) {
        let barY = bossHeight * 0.5 + 12
        let bg = SKShapeNode(rectOf: CGSize(width: barWidth + 4, height: 10), cornerRadius: 4)
        bg.fillColor = SKColor.black.withAlphaComponent(0.65)
        bg.strokeColor = SKColor.white.withAlphaComponent(0.4)
        bg.lineWidth = 1
        bg.position = CGPoint(x: 0, y: barY)
        parent.addChild(bg)

        healthFillNode.position = CGPoint(x: 0, y: barY)
        parent.addChild(healthFillNode)
    }

    func update(
        dt: TimeInterval,
        playerPosition: CGPoint?,
        onShoot: (CGPoint, CGVector) -> Void
    ) {
        guard let health = component(ofType: HealthComponent.self),
              let sprite = component(ofType: SpriteComponent.self) else { return }

        let ratio = CGFloat(health.currentHealth) / CGFloat(max(1, health.maxHealth))
        healthFillNode.xScale = max(0.02, ratio)

        let nextPhase: Int
        if ratio <= 0.25 {
            nextPhase = 3
        } else if ratio <= 0.50 {
            nextPhase = 2
        } else {
            nextPhase = 1
        }

        if nextPhase != phase {
            phase = nextPhase
            applyPhaseVisuals(sprite: sprite.node)
        }

        switch phase {
        case 1:
            patrolHorizontally(sprite: sprite)
        case 2:
            patrolHorizontally(sprite: sprite)
            shootCooldown -= dt
            if shootCooldown <= 0 {
                shootCooldown = isFinal ? 1.15 : 1.45
                shootSpread(from: sprite.position, onShoot: onShoot)
            }
        default:
            shootCooldown -= dt
            if shootCooldown <= 0 {
                shootCooldown = 1.6
                shootSpread(from: sprite.position, onShoot: onShoot)
            }
            chargePlayer(dt: dt, sprite: sprite, target: playerPosition)
        }
    }

    private func applyPhaseVisuals(sprite: SKSpriteNode) {
        switch phase {
        case 2:
            sprite.color = SKColor(red: 1.0, green: 0.45, blue: 0.10, alpha: 1.0)
            healthFillNode.fillColor = SKColor(red: 1.0, green: 0.45, blue: 0.10, alpha: 1.0)
            component(ofType: MovementComponent.self)?.speed = Balance.enemyBasicSpeed * 1.05
        case 3:
            sprite.color = SKColor(red: 0.98, green: 0.16, blue: 0.32, alpha: 1.0)
            healthFillNode.fillColor = SKColor(red: 0.98, green: 0.16, blue: 0.32, alpha: 1.0)
            component(ofType: MovementComponent.self)?.speed = Balance.enemyBasicSpeed * 1.45
        default:
            break
        }
    }

    private func patrolHorizontally(sprite: SpriteComponent) {
        guard let movement = component(ofType: MovementComponent.self) else { return }
        let dx: CGFloat = movement.direction.dx >= 0 ? 1 : -1
        movement.face(CGVector(dx: dx, dy: 0))

        if abs(sprite.position.y - homeY) > 4 {
            let pullY: CGFloat = sprite.position.y < homeY ? 1 : -1
            movement.face(CGVector(dx: dx, dy: pullY * 0.5))
        }
    }

    private func shootSpread(from origin: CGPoint, onShoot: (CGPoint, CGVector) -> Void) {
        let muzzle = CGPoint(x: origin.x, y: origin.y - 34)
        let angles: [CGFloat] = [-0.42, 0.0, 0.42]
        for angle in angles {
            let dir = CGVector(dx: sin(angle), dy: -cos(angle))
            onShoot(muzzle, dir)
        }
    }

    private func chargePlayer(dt: TimeInterval, sprite: SpriteComponent, target: CGPoint?) {
        guard let movement = component(ofType: MovementComponent.self) else { return }

        if isCharging {
            if sprite.position.y <= 210 {
                isCharging = false
                chargeCooldown = 2.2
            }
            return
        }

        chargeCooldown -= dt
        if chargeCooldown <= 0, let target = target {
            isCharging = true
            let dx = target.x - sprite.position.x
            let dy = target.y - sprite.position.y
            let length = max(1, hypot(dx, dy))
            movement.speed = Balance.enemyBasicSpeed * 2.5
            movement.face(CGVector(dx: dx / length, dy: dy / length))
        } else {
            movement.speed = Balance.enemyBasicSpeed * 1.25
            patrolHorizontally(sprite: sprite)
        }
    }
}
