//
//  MovementComponent.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

/// Velocidad de una entidad. `velocity` siempre es `direction * speed`.
final class MovementComponent: GKComponent {
    var speed: CGFloat {
        didSet { refreshVelocity() }
    }

    var direction: CGVector {
        didSet { refreshVelocity() }
    }

    private(set) var velocity: CGVector = .zero

    init(speed: CGFloat, direction: CGVector = .zero) {
        self.speed = speed
        self.direction = direction
        super.init()
        refreshVelocity()
    }

    func face(_ direction: CGVector) {
        self.direction = direction
    }

    private func refreshVelocity() {
        velocity = CGVector(dx: direction.dx * speed, dy: direction.dy * speed)
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
