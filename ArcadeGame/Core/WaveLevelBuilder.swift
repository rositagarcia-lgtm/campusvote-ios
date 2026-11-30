//
//  WaveLevelBuilder.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import Foundation

enum WaveLevelBuilder {

    static func build(id: String) -> LevelData {
        let num = Balance.levelNumber(from: id)
        let waves: [Wave]

        if num % 5 == 0 {
            waves = [
                Wave(pattern: .vFormation(count: 4), delay: 0.7, enemyType: .hunter),
                Wave(pattern: .boss(isFinal: num >= 10), delay: 4.5, enemyType: .boss)
            ]
        } else {
            switch num {
            case 1:
                waves = [
                    Wave(pattern: .vFormation(count: 3), delay: 0.7, enemyType: .basic),
                    Wave(pattern: .zigzag(count: 4), delay: 5.5, enemyType: .basic)
                ]
            case 2:
                waves = [
                    Wave(pattern: .zigzag(count: 4), delay: 0.7, enemyType: .basic),
                    Wave(pattern: .circleFormation(count: 5), delay: 5.5, enemyType: .hunter),
                    Wave(pattern: .vFormation(count: 3), delay: 11.0, enemyType: .tank)
                ]
            case 3:
                waves = [
                    Wave(pattern: .vFormation(count: 5), delay: 0.7, enemyType: .hunter),
                    Wave(pattern: .circleFormation(count: 4), delay: 6.0, enemyType: .tank)
                ]
            default:
                let extra = min(4, num / 2)
                waves = [
                    Wave(pattern: .vFormation(count: 4 + extra), delay: 0.7, enemyType: .hunter),
                    Wave(pattern: .zigzag(count: 4 + extra), delay: 5.5, enemyType: .tank),
                    Wave(pattern: .circleFormation(count: 5 + extra), delay: 11.0, enemyType: .hunter)
                ]
            }
        }

        return LevelData(
            id: id,
            gravity: 0,
            durationSeconds: TimeInterval(35 + num * 5),
            waves: waves
        )
    }
}
