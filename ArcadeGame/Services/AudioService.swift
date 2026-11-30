import AVFoundation
import SpriteKit

final class AudioService: AudioServicing {
    static var sceneProvider: (() -> SKScene?)?

    private let saveManager: SaveManager
    private let effectsHost = SKNode()
    private var musicPlayer: AVAudioPlayer?

    init(saveManager: SaveManager = SaveManager()) {
        self.saveManager = saveManager
    }

    func play(_ cue: GameAudioCue) {
        guard saveManager.areSoundEffectsEnabled else { return }

        let fileName: String
        switch cue {
        case .menuSelection:
            fileName = Balance.menuSelectionSound
        case .levelStarted:
            fileName = Balance.levelStartedSound
        case .levelCompleted:
            fileName = Balance.levelCompletedSound
        case .coinCollected:
            fileName = Balance.coinCollectedSound
        case .playerDamaged:
            fileName = Balance.playerDamagedSound
        case .levelFailed:
            fileName = Balance.levelFailedSound
        case .laserFired:
            fileName = Balance.laserSound
        }

        let hasResource = ["wav", "mp3", "caf", "m4a"].contains { ext in
            Bundle.main.url(forResource: fileName, withExtension: ext) != nil
        }
        guard hasResource else { return }

        if let scene = AudioService.sceneProvider?(), effectsHost.scene !== scene {
            effectsHost.removeFromParent()
            scene.addChild(effectsHost)
        }
        effectsHost.run(SKAction.playSoundFileNamed(fileName, waitForCompletion: false))
    }

    func startBackgroundMusic() {
        guard saveManager.isMusicEnabled else { return }
        guard let url = Bundle.main.url(
            forResource: Balance.backgroundMusicName,
            withExtension: Balance.backgroundMusicExtension
        ) else { return }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = Balance.infiniteLoops
            player.prepareToPlay()
            player.play()
            musicPlayer = player
        } catch {
            musicPlayer = nil
        }
    }

    func stopBackgroundMusic() {
        musicPlayer?.stop()
        musicPlayer = nil
    }

    func applyPreferences() {
        if saveManager.isMusicEnabled {
            startBackgroundMusic()
        } else {
            stopBackgroundMusic()
        }
    }
}
