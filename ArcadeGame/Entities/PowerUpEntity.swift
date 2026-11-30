import SpriteKit
import GameplayKit
import UIKit

enum PowerUpKind: CaseIterable {
    case weaponBoost
    case shieldRepair
    case screenBomb
    case temporaryShield
    case coinMagnet

    static func randomDrop() -> PowerUpKind {
        let roll = Int.random(in: 0..<100)
        switch roll {
        case 0..<30:  return .weaponBoost
        case 30..<52: return .shieldRepair
        case 52..<70: return .temporaryShield
        case 70..<88: return .coinMagnet
        default:      return .screenBomb
        }
    }
}

final class PowerUpEntity: GKEntity {
    let kind: PowerUpKind

    private static let bombSymbolTexture: SKTexture? = symbolTexture(
        systemName: "flame.fill",
        pointSize: 22,
        tint: UIColor(red: 1.0, green: 0.92, blue: 0.25, alpha: 1.0)
    )

    private static let magnetSymbolTexture: SKTexture? = symbolTexture(
        systemName: "magnet",
        pointSize: 22,
        tint: .white
    )

    init(kind: PowerUpKind, position: CGPoint) {
        self.kind = kind
        super.init()

        let (textureName, tint, blend) = appearance(for: kind)
        let sprite = SpriteComponent(
            textureNamed: textureName,
            size: Balance.powerUpSize,
            position: position
        )
        sprite.node.color = tint
        sprite.node.colorBlendFactor = blend
        attachSymbolBadge(to: sprite.node, for: kind)
        addComponent(sprite)

        addComponent(MovementComponent(speed: Balance.powerUpFallSpeed, direction: CGVector(dx: 0, dy: -1)))
        addComponent(
            HitboxComponent(
                node: sprite.node,
                shape: .circle(radius: Balance.powerUpSize.width * 0.5),
                category: .powerUp,
                contact: .player,
                collision: .none,
                affectedByGravity: false
            )
        )

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.18, duration: 0.35),
            SKAction.scale(to: 0.94, duration: 0.35)
        ])
        sprite.node.run(SKAction.repeatForever(pulse))
        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }

    private func appearance(for kind: PowerUpKind) -> (String, SKColor, CGFloat) {
        switch kind {
        case .weaponBoost:
            return (Balance.powerUpWeaponTextureName, .white, 0.0)
        case .shieldRepair:
            return (Balance.powerUpShieldTextureName, SKColor(red: 0.22, green: 0.88, blue: 0.45, alpha: 1.0), 0.70)
        case .screenBomb:
            return (Balance.powerUpWeaponTextureName, SKColor(red: 0.98, green: 0.20, blue: 0.28, alpha: 1.0), 0.90)
        case .temporaryShield:
            return (Balance.powerUpShieldTextureName, SKColor(red: 0.15, green: 0.65, blue: 1.0, alpha: 1.0), 0.90)
        case .coinMagnet:
            return (Balance.coinTextureName, SKColor(red: 0.72, green: 0.28, blue: 1.0, alpha: 1.0), 0.90)
        }
    }

    private func attachSymbolBadge(to parentNode: SKSpriteNode, for kind: PowerUpKind) {
        let symbolTexture: SKTexture?
        switch kind {
        case .screenBomb:
            symbolTexture = Self.bombSymbolTexture
        case .coinMagnet:
            symbolTexture = Self.magnetSymbolTexture
        default:
            symbolTexture = nil
        }

        guard let symbolTexture else { return }
        let badgeSize = min(Balance.powerUpSize.width, Balance.powerUpSize.height) * 0.68
        let badge = SKSpriteNode(texture: symbolTexture, size: CGSize(width: badgeSize, height: badgeSize))
        badge.zPosition = 2
        parentNode.addChild(badge)
    }

    private static func symbolTexture(systemName: String, pointSize: CGFloat, tint: UIColor) -> SKTexture? {
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: .bold)
        guard let baseImage = UIImage(systemName: systemName, withConfiguration: config)?
            .withTintColor(tint, renderingMode: .alwaysOriginal) else {
            return nil
        }

        let canvasSize = CGSize(width: pointSize * 1.45, height: pointSize * 1.45)
        let renderer = UIGraphicsImageRenderer(size: canvasSize)
        let renderedImage = renderer.image { _ in
            let origin = CGPoint(
                x: (canvasSize.width - baseImage.size.width) * 0.5,
                y: (canvasSize.height - baseImage.size.height) * 0.5
            )
            baseImage.draw(at: origin)
        }
        return SKTexture(image: renderedImage)
    }
}
