import SpriteKit
import GameplayKit

final class EnemyEntity: GKEntity {
    let enemyType: EnemyType

    init(type: EnemyType = .basic, position: CGPoint) {
        self.enemyType = type
        super.init()

        let spec = EnemyEntity.specification(for: type)
        let sprite = SpriteComponent(
            textureNamed: Balance.enemyTextureName,
            size: spec.size,
            position: position
        )
        if let tint = spec.tintColor {
            sprite.node.color = tint
            sprite.node.colorBlendFactor = 0.65
        }
        addComponent(sprite)

        let initialDirection = Bool.random()
            ? CGVector(dx: 1, dy: -0.2)
            : CGVector(dx: -1, dy: -0.2)
        addComponent(MovementComponent(speed: spec.speed, direction: initialDirection))
        addComponent(HealthComponent(maxHealth: spec.maxHealth))
        addComponent(
            HitboxComponent(
                node: sprite.node,
                category: .enemy,
                contact: .player,
                collision: .ground,
                affectedByGravity: false
            )
        )

        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }

    var scoreReward: Int {
        switch enemyType {
        case .basic:  return Balance.enemyKillScore
        case .hunter: return Balance.enemyKillScore + 15
        case .tank:   return Balance.enemyKillScore * 2
        case .boss:   return Balance.enemyKillScore * 10
        }
    }

    private struct Spec {
        let size: CGSize
        let speed: CGFloat
        let maxHealth: Int
        let tintColor: SKColor?
    }

    private static func specification(for type: EnemyType) -> Spec {
        let base = Balance.enemySize
        switch type {
        case .basic:
            return Spec(
                size: base,
                speed: Balance.enemyBasicSpeed,
                maxHealth: Balance.enemyMaxHealth,
                tintColor: nil
            )
        case .hunter:
            return Spec(
                size: CGSize(width: base.width * 0.92, height: base.height * 0.92),
                speed: Balance.enemyBasicSpeed * 1.45,
                maxHealth: Balance.enemyMaxHealth,
                tintColor: SKColor(red: 1.0, green: 0.55, blue: 0.12, alpha: 1.0)
            )
        case .tank:
            return Spec(
                size: CGSize(width: base.width * 1.32, height: base.height * 1.32),
                speed: Balance.enemyBasicSpeed * 0.62,
                maxHealth: 5,
                tintColor: SKColor(red: 0.68, green: 0.25, blue: 1.0, alpha: 1.0)
            )
        case .boss:
            return Spec(
                size: CGSize(width: base.width * 2.15, height: base.height * 2.15),
                speed: Balance.enemyBasicSpeed * 0.58,
                maxHealth: 28,
                tintColor: SKColor(red: 1.0, green: 0.80, blue: 0.15, alpha: 1.0)
            )
        }
    }
}
