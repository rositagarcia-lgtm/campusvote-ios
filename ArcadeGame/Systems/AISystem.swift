//
//  AISystem.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

/// Persecución simple: los enemigos apuntan al jugador si está dentro del radio de Balance.
final class AISystem: UpdatableSystem {
    func update(dt: TimeInterval, entities: [GKEntity]) {
        let playerPosition = entities
            .compactMap { $0 as? PlayerEntity }
            .first?
            .component(ofType: SpriteComponent.self)?
            .position

        for entity in entities {
            guard entity is EnemyEntity,
                  let movement = entity.component(ofType: MovementComponent.self),
                  let sprite = entity.component(ofType: SpriteComponent.self) else { continue }

            guard let target = playerPosition else {
                movement.face(Balance.enemyPatrolDirection)
                continue
            }

            let offset = CGVector(
                dx: target.x - sprite.position.x,
                dy: target.y - sprite.position.y
            )
            let distance = hypot(offset.dx, offset.dy)

            guard distance > CGFloat.zero, distance <= Balance.enemyDetectionRadius else {
                movement.face(Balance.enemyPatrolDirection)
                continue
            }

            movement.face(CGVector(dx: offset.dx / distance, dy: offset.dy / distance))
        }
    }
}
