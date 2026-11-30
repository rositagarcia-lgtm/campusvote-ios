import SpriteKit
import GameplayKit

final class ProjectileEntity: GKEntity {
    init(position: CGPoint) {
        super.init()

        let sprite = SpriteComponent(
            textureNamed: Balance.projectileTextureName,
            size: Balance.projectileSize,
            position: position
        )
        addComponent(sprite)
        addComponent(
            MovementComponent(
                speed: Balance.projectileSpeed,
                direction: CGVector(dx: 0, dy: 1)
            )
        )
        addComponent(
            HitboxComponent(
                node: sprite.node,
                category: .projectile,
                contact: .enemy,
                affectedByGravity: false
            )
        )

        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
