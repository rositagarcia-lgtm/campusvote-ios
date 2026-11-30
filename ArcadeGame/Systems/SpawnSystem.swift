import GameplayKit
import CoreGraphics

final class SpawnSystem: UpdatableSystem {
    private let waves: [Wave]
    private let arenaSize: CGSize
    private var nextIndex: Int = 0
    private var elapsed: TimeInterval = 0
    private let onSpawn: (GKEntity) -> Void

    init(waves: [Wave], arenaSize: CGSize, onSpawn: @escaping (GKEntity) -> Void) {
        self.waves = waves.sorted { $0.delay < $1.delay }
        self.arenaSize = arenaSize
        self.onSpawn = onSpawn
    }

    func update(dt: TimeInterval, entities: [GKEntity]) {
        elapsed += dt
        while nextIndex < waves.count, waves[nextIndex].delay <= elapsed {
            deploy(waves[nextIndex])
            nextIndex += 1
        }
    }

    private func deploy(_ wave: Wave) {
        let positions = FormationCalculator.points(for: wave.pattern, in: arenaSize)
        for position in positions {
            if case .boss(let isFinal) = wave.pattern {
                onSpawn(BossEntity(position: position, isFinal: isFinal))
            } else {
                onSpawn(EnemyEntity(type: wave.enemyType, position: position))
            }
        }
    }
}
