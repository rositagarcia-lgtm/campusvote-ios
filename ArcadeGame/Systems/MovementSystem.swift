//
//  MovementSystem.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

/// Mueve cada entidad con `MovementComponent` + `SpriteComponent` usando su velocidad * dt.
final class MovementSystem: UpdatableSystem {
    func update(dt: TimeInterval, entities: [GKEntity]) {
        for entity in entities {
            guard let movement = entity.component(ofType: MovementComponent.self),
                  let sprite = entity.component(ofType: SpriteComponent.self) else { continue }

            let delta = CGVector(
                dx: movement.velocity.dx * CGFloat(dt),
                dy: movement.velocity.dy * CGFloat(dt)
            )
            sprite.position = CGPoint(
                x: sprite.position.x + delta.dx,
                y: sprite.position.y + delta.dy
            )
        }
    }
}
