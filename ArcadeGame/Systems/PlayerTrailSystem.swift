import SpriteKit
import GameplayKit

final class PlayerTrailSystem: UpdatableSystem {
    private var trailPositions: [CGPoint] = []
    private let maxTrailLength = 8
    private var trailNodes: [SKSpriteNode] = []
    private weak var world: SKNode?
    private var sampleAccumulator: TimeInterval = 0

    init(world: SKNode) {
        self.world = world
    }

    func update(dt: TimeInterval, entities: [GKEntity]) {
        guard let world = world,
              let player = entities.first(where: { $0 is PlayerEntity }),
              let sprite = player.component(ofType: SpriteComponent.self) else {
            hideAllNodes()
            return
        }

        if trailNodes.isEmpty {
            buildPool(in: world, texture: sprite.node.texture, size: sprite.node.size)
        }

        sampleAccumulator += dt
        if sampleAccumulator >= 0.016 {
            sampleAccumulator = 0
            trailPositions.insert(sprite.position, at: 0)
            if trailPositions.count > maxTrailLength {
                trailPositions.removeLast()
            }
        }

        for index in 0..<trailNodes.count {
            let ghost = trailNodes[index]
            guard index < trailPositions.count else {
                ghost.isHidden = true
                continue
            }

            let progress = CGFloat(index + 1) / CGFloat(maxTrailLength + 1)
            ghost.isHidden = false
            ghost.position = trailPositions[index]
            ghost.zRotation = sprite.node.zRotation
            ghost.alpha = (1.0 - progress) * 0.38
            ghost.setScale(1.0 - progress * 0.42)
        }
    }

    private func buildPool(in world: SKNode, texture: SKTexture?, size: CGSize) {
        let tint = SKColor(red: 0.15, green: 0.88, blue: 1.0, alpha: 1.0)
        for _ in 0..<maxTrailLength {
            let ghost = SKSpriteNode(texture: texture, color: tint, size: size)
            ghost.colorBlendFactor = 0.75
            ghost.blendMode = .add
            ghost.zPosition = -1
            ghost.isHidden = true
            world.addChild(ghost)
            trailNodes.append(ghost)
        }
    }

    private func hideAllNodes() {
        trailPositions.removeAll()
        trailNodes.forEach { $0.isHidden = true }
    }
}
