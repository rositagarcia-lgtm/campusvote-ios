//
//  SKPhysicsBody.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

extension SKPhysicsBody {
    func setCategories(
        category: PhysicsCategory,
        contact: PhysicsCategory = .none,
        collision: PhysicsCategory = .none
    ) {
        categoryBitMask = category.rawValue
        contactTestBitMask = contact.rawValue
        collisionBitMask = collision.rawValue
    }
}
