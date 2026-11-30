import SpriteKit
import GameplayKit

final class PlayerEntity: GKEntity {
    init(position: CGPoint = .zero, stats: EffectivePlayerStats = EffectivePlayerStats(
        speed: Balance.playerSpeed,
        maxHealth: Balance.playerMaxHealth,
        hasPermanentDoubleShot: false,
        hasRegenerativeShield: false
    )) {
        super.init()

        let sprite = SpriteComponent(
            textureNamed: Balance.playerTextureName,
            size: Balance.playerSize,
            position: position
        )
        addComponent(sprite)
        addComponent(MovementComponent(speed: stats.speed))
        addComponent(HealthComponent(maxHealth: stats.maxHealth))
        addComponent(
            HitboxComponent(
                node: sprite.node,
                category: .player,
                contact: [.enemy, .coin, .powerUp, .enemyProjectile],
                collision: .ground
            )
        )

        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
