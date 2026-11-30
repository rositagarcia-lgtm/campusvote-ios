//
//  UpdatableSystem.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import GameplayKit

/// Contrato único para toda la lógica pura del juego. Los sistemas no conocen escenas.
protocol UpdatableSystem: AnyObject {
    func update(dt: TimeInterval, entities: [GKEntity])
}
