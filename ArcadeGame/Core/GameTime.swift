//
//  GameTime.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import Foundation

struct GameTime {
    private var last: TimeInterval?
    private var accumulator: TimeInterval = 0

    let fixedStep: TimeInterval
    let maxDeltaTime: TimeInterval
    let maxStepsPerFrame: Int

    /// Delta time real (clamped) del último frame, útil para animaciones o cámara
    private(set) var deltaTime: TimeInterval = 0

    /// FPS estimados y suavizados del último frame para mostrar en el HUD
    private(set) var currentFPS: Int = 60

    /// Factor [0.0, 1.0) para interpolar posiciones visuales entre ticks fijos
    var alpha: Double {
        accumulator / fixedStep
    }

    init(
        fixedFPS: Double = 60.0,
        maxDeltaTime: TimeInterval = 0.25,
        maxStepsPerFrame: Int = 5
    ) {
        self.fixedStep = 1.0 / fixedFPS
        self.maxDeltaTime = maxDeltaTime
        self.maxStepsPerFrame = maxStepsPerFrame
    }

    mutating func advance(_ currentTime: TimeInterval) -> Int {
        guard let lastTime = last else {
            last = currentTime
            deltaTime = 0
            return 0
        }

        // Clamp evita saltos bruscos tras lag spikes o volver de background
        let dt = max(0, min(currentTime - lastTime, maxDeltaTime))
        last = currentTime
        deltaTime = dt

        if dt > 0 {
            let instantFPS = 1.0 / dt
            let smoothed = Double(currentFPS) * 0.85 + instantFPS * 0.15
            currentFPS = max(1, min(120, Int(smoothed.rounded())))
        }

        accumulator += dt

        var steps = 0
        while accumulator >= fixedStep && steps < maxStepsPerFrame {
            accumulator -= fixedStep
            steps += 1
        }

        // Si alcanzamos el tope de pasos, descartamos el exceso para evitar spiral of death
        if steps == maxStepsPerFrame {
            accumulator = 0
        }

        return steps
    }

    /// Llamar al reanudar tras una pausa para evitar saltos en el primer frame
    mutating func reset() {
        last = nil
        accumulator = 0
        deltaTime = 0
        currentFPS = 60
    }
}
