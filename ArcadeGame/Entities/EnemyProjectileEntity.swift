import SpriteKit
import GameplayKit

final class EnemyProjectileEntity: GKEntity {
    init(position: CGPoint, direction: CGVector) {
        super.init()

        let size = CGSize(width: 9, height: 9)
        let sprite = SpriteComponent(
            textureNamed: Balance.coinTextureName,
            size: size,
            position: position
        )
        sprite.node.color = SKColor(red: 1.0, green: 0.22, blue: 0.35, alpha: 1.0)
        sprite.node.colorBlendFactor = 0.85
        addComponent(sprite)

        addComponent(MovementComponent(speed: 250, direction: direction))
        addComponent(
            HitboxComponent(
                node: sprite.node,
                shape: .circle(radius: 4.5),
                category: .enemyProjectile,
                contact: .player,
                collision: .none,
                affectedByGravity: false
            )
        )

        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
