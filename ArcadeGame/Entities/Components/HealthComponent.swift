//
//  HealthComponent.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import GameplayKit

/// Vida de una entidad. Nunca baja de cero, por lo que `isDead` es determinista.
final class HealthComponent: GKComponent {
    private(set) var currentHealth: Int
    let maxHealth: Int

    var isDead: Bool { currentHealth <= Int.zero }

    init(maxHealth: Int) {
        self.maxHealth = Swift.max(Int.zero, maxHealth)
        self.currentHealth = self.maxHealth
        super.init()
    }

    func takeDamage(_ damage: Int) {
        guard damage > Int.zero, !isDead else { return }
        currentHealth = Swift.max(Int.zero, currentHealth - damage)
    }

    func heal(_ amount: Int) {
        guard amount > Int.zero else { return }
        currentHealth = Swift.min(maxHealth, currentHealth + amount)
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }
}
