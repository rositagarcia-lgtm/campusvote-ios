import Foundation

struct LevelMission {
    enum MissionType {
        case collectCoins(Int)
        case destroyEnemies(Int)
        case completeWithoutDamage
        case finishUnderTime(TimeInterval)
    }

    let type: MissionType
    let target: Int
    var progress: Int = 0

    init(type: MissionType) {
        self.type = type
        switch type {
        case .collectCoins(let amount):
            self.target = amount
        case .destroyEnemies(let count):
            self.target = count
        case .completeWithoutDamage:
            self.target = 1
        case .finishUnderTime(let seconds):
            self.target = Int(seconds)
        }
    }

    var isCompleted: Bool {
        progress >= target
    }

    var stars: Int {
        isCompleted ? 1 : 0
    }

    var descriptionText: String {
        switch type {
        case .collectCoins(let amount):
            return "Recoge \(amount) monedas (\(min(progress, amount))/\(amount))"
        case .destroyEnemies(let count):
            return "Destruye \(count) enemigos (\(min(progress, count))/\(count))"
        case .completeWithoutDamage:
            return "Completa sin recibir daño"
        case .finishUnderTime(let seconds):
            return "Termina en menos de \(Int(seconds))s"
        }
    }

    static func defaultMissions(for level: LevelData) -> [LevelMission] {
        let num = Balance.levelNumber(from: level.id)
        let totalEnemies = max(1, level.totalEnemiesCount)
        let coinGoal = max(3, min(totalEnemies, 3 + num))
        let timeGoal = max(14.0, level.durationSeconds * 0.65)

        var list: [LevelMission] = [
            LevelMission(type: .destroyEnemies(totalEnemies)),
            LevelMission(type: .collectCoins(coinGoal))
        ]

        if num % 2 == 1 {
            list.append(LevelMission(type: .finishUnderTime(timeGoal)))
        } else {
            list.append(LevelMission(type: .completeWithoutDamage))
        }

        return list
    }
}

struct LevelResult {
    let levelID: String
    let score: Int
    let missionsCompleted: Int
    let stars: Int // 0-3
    let missions: [LevelMission]
}
