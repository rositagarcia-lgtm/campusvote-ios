import Foundation

struct DailyChallenge: Codable {
    let date: Date
    let objective: String
    let reward: Int
    let targetCount: Int

    static func daySeed(for date: Date) -> Int {
        Int(date.timeIntervalSince1970 / 86400)
    }

    static func generate(for date: Date) -> DailyChallenge {
        let seed = daySeed(for: date)
        srand48(seed)

        let objectives = [
            "Destruye 50 drones",
            "Recoge 100 monedas",
            "Completa 3 niveles sin daño",
            "Alcanza combo x8"
        ]
        let targets = [50, 100, 3, 8]
        let rewards = [200, 300, 500, 1000]

        let index = Int(drand48() * Double(objectives.count))
        return DailyChallenge(
            date: date,
            objective: objectives[index],
            reward: rewards[index],
            targetCount: targets[index]
        )
    }
}
