//
//  HitboxComponent.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

enum HitboxShape {
    case rectangle
    case circle(radius: CGFloat)
}

/// Configura el `SKPhysicsBody` del nodo usando las categorías del proyecto.
final class HitboxComponent: GKComponent {
    let category: PhysicsCategory
    let contact: PhysicsCategory
    let collision: PhysicsCategory

    init(
        node: SKSpriteNode,
        shape: HitboxShape = .rectangle,
        category: PhysicsCategory,
        contact: PhysicsCategory = .none,
        collision: PhysicsCategory = .none,
        affectedByGravity: Bool = true
    ) {
        self.category = category
        self.contact = contact
        self.collision = collision

        let body: SKPhysicsBody
        switch shape {
        case .rectangle:
            body = SKPhysicsBody(rectangleOf: node.size)
        case .circle(let radius):
            body = SKPhysicsBody(circleOfRadius: radius)
        }
        body.setCategories(category: category, contact: contact, collision: collision)
        body.affectedByGravity = affectedByGravity
        node.physicsBody = body

        super.init()
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
