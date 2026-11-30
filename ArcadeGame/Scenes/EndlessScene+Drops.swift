//
//  EndlessScene+Drops.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

extension EndlessScene {

    func spawnEnemyExplosion(at point: CGPoint, allowDrop: Bool = true) {
        waveEnemiesRemaining = max(0, waveEnemiesRemaining - 1)
        let destroyed = max(0, waveTotalEnemies - waveEnemiesRemaining)
        hud.updateWaveProgress(levelNumber: waveNumber, destroyed: destroyed, total: waveTotalEnemies)

        let ring = SKShapeNode(circleOfRadius: 10)
        ring.strokeColor = SKColor(red: 0.96, green: 0.20, blue: 0.48, alpha: 1.0)
        ring.fillColor = SKColor(red: 0.96, green: 0.20, blue: 0.48, alpha: 0.30)
        ring.lineWidth = 2.5
        ring.position = point
        world.addChild(ring)

        let expand = SKAction.group([
            SKAction.scale(to: 3.4, duration: 0.28),
            SKAction.fadeOut(withDuration: 0.28)
        ])
        ring.run(SKAction.sequence([expand, SKAction.removeFromParent()]))

        spawnExplosion(
            at: point,
            color: SKColor(red: 1.0, green: 0.38, blue: 0.22, alpha: 1.0),
            count: 24
        )

        guard allowDrop else { return }

        let coin = CoinEntity(position: point)
        coin.addComponent(MovementComponent(speed: 95, direction: CGVector(dx: 0, dy: -1)))
        addEntity(coin)

        if Double.random(in: 0...1) <= Balance.powerUpDropChance {
            addEntity(PowerUpEntity(kind: PowerUpKind.randomDrop(), position: point))
        }
    }
}
