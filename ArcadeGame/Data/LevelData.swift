import Foundation
import CoreGraphics

enum EnemyType: String, Codable {
    case basic
    case hunter
    case tank
    case boss
}

enum WavePattern: Codable, Equatable {
    case vFormation(count: Int)
    case circleFormation(count: Int)
    case zigzag(count: Int)
    case boss(isFinal: Bool)

    var enemyCount: Int {
        switch self {
        case .vFormation(let count),
             .circleFormation(let count),
             .zigzag(let count):
            return max(1, count)
        case .boss:
            return 1
        }
    }
}

struct Wave: Codable, Equatable {
    let pattern: WavePattern
    let delay: TimeInterval
    let enemyType: EnemyType
}

struct LevelData: Codable, Equatable {
    let id: String
    let gravity: CGFloat
    let durationSeconds: TimeInterval
    let waves: [Wave]

    var totalEnemiesCount: Int {
        waves.reduce(0) { $0 + $1.pattern.enemyCount }
    }
}
