import Foundation

protocol SaveManaging: AnyObject {
    var highScore: Int { get }
    var unlockedLevelID: String { get set }
    var isMusicEnabled: Bool { get set }
    var areSoundEffectsEnabled: Bool { get set }
    var isHapticsEnabled: Bool { get set }

    func saveHighScore(_ score: Int)
    func loadHighScore() -> Int
    func unlockLevel(_ levelID: String)
    func isLevelUnlocked(_ levelID: String) -> Bool
}

enum GameAudioCue {
    case menuSelection
    case levelStarted
    case levelCompleted
    case coinCollected
    case playerDamaged
    case levelFailed
    case laserFired
}

protocol AudioServicing: AnyObject {
    func play(_ cue: GameAudioCue)
    func startBackgroundMusic()
    func stopBackgroundMusic()
    func applyPreferences()
}

final class ServiceLocator {
    static let shared = ServiceLocator()
    private var services: [ObjectIdentifier: Any] = [:]

    private init() {}

    func register<T>(_ service: T, for type: T.Type) {
        services[ObjectIdentifier(type)] = service
    }

    func resolve<T>(_ type: T.Type) -> T? {
        services[ObjectIdentifier(type)] as? T
    }
}
