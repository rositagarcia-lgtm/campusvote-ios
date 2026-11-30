//
//  CoinEntity.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

final class CoinEntity: GKEntity {
    init(position: CGPoint) {
        super.init()

        let sprite = SpriteComponent(
            textureNamed: Balance.coinTextureName,
            size: Balance.coinSize,
            position: position
        )
        addComponent(sprite)
        addComponent(
            HitboxComponent(
                node: sprite.node,
                shape: .circle(radius: Balance.coinRadius),
                category: .coin,
                contact: .player,
                collision: .none,
                affectedByGravity: false
            )
        )

        sprite.node.entity = self
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
