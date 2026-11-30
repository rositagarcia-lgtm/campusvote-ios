import SpriteKit
import UIKit

protocol SceneManagerDelegate: AnyObject {
    func sceneManagerDidRequestPlay(_ manager: SceneManager, levelID: String)
    func sceneManagerDidRequestEndless(_ manager: SceneManager)
    func sceneManagerDidRequestUpgrades(_ manager: SceneManager, fromGameOver: Bool)
    func sceneManagerDidRequestBackFromUpgrades(_ manager: SceneManager)
    func sceneManagerDidRequestNextLevel(_ manager: SceneManager)
    func sceneManagerDidRequestSettings(_ manager: SceneManager)
    func sceneManagerDidRequestRestart(_ manager: SceneManager)
    func sceneManagerDidRequestMenu(_ manager: SceneManager)
    func sceneManagerDidRequestPause(_ manager: SceneManager)
    func sceneManagerDidFireLaser(_ manager: SceneManager)
    func sceneManagerDidRequestClaimDailyChallenge(_ manager: SceneManager)
    func sceneManager(_ manager: SceneManager, didPurchaseUpgrade upgrade: UpgradeType) -> Bool
    func sceneManager(_ manager: SceneManager, didFinishLevelWithRemainingTime remaining: TimeInterval, result: LevelResult)
    func sceneManager(_ manager: SceneManager, didFinishEndlessAtWave wave: Int)
}

final class SceneManager {
    weak var view: SKView?
    weak var delegate: SceneManagerDelegate?

    private let transitionDuration: TimeInterval
    private(set) weak var currentScene: SKScene?

    init(view: SKView? = nil, transitionDuration: TimeInterval = Balance.sceneTransitionDuration) {
        self.view = view
        self.transitionDuration = transitionDuration
    }

    func presentMainMenu(
        bestScore: Int,
        coins: Int,
        unlockedLevelID: String,
        selectedLevelID: String,
        starsByLevel: [String: Int],
        dailyChallenge: DailyChallenge,
        dailyProgress: Int,
        dailyClaimed: Bool
    ) {
        let scene = MainMenuScene(size: canvasSize)
        scene.configure(
            bestScore: bestScore,
            coins: coins,
            unlockedLevelID: unlockedLevelID,
            selectedLevelID: selectedLevelID,
            starsByLevel: starsByLevel,
            dailyChallenge: dailyChallenge,
            dailyProgress: dailyProgress,
            dailyClaimed: dailyClaimed
        )
        scene.menuDelegate = self
        present(scene)
    }

    func presentUpgrades(coins: Int, upgrades: PlayerUpgrades) {
        let scene = UpgradesScene(size: canvasSize)
        scene.configure(coins: coins, upgrades: upgrades)
        scene.upgradesDelegate = self
        present(scene)
    }

    func presentSettingsOverlay(saveManager: SaveManager, audioService: AudioService, hapticsService: HapticsService) {
        guard let view = view else { return }
        let settings = SettingsView(
            frame: view.bounds,
            saveManager: saveManager,
            audioService: audioService,
            hapticsService: hapticsService
        )
        view.addSubview(settings)
    }

    func presentLevel(
        _ level: LevelData,
        initialScore: Int,
        playerStats: EffectivePlayerStats,
        hasDoubleWeapon: Bool,
        stateMachine: GameStateMachine
    ) {
        let scene = LevelScene(size: canvasSize)
        scene.configure(
            level: level,
            initialScore: initialScore,
            playerStats: playerStats,
            hasDoubleWeapon: hasDoubleWeapon,
            stateMachine: stateMachine,
            onPause: { [weak self] in
                guard let self = self else { return }
                self.delegate?.sceneManagerDidRequestPause(self)
            },
            onFinished: { [weak self] remaining, result in
                guard let self = self else { return }
                self.delegate?.sceneManager(self, didFinishLevelWithRemainingTime: remaining, result: result)
            },
            onLaserFired: { [weak self] in
                guard let self = self else { return }
                self.delegate?.sceneManagerDidFireLaser(self)
            }
        )
        present(scene)
    }

    func presentEndless(playerStats: EffectivePlayerStats, stateMachine: GameStateMachine) {
        let scene = EndlessScene(size: canvasSize)
        scene.configure(
            playerStats: playerStats,
            stateMachine: stateMachine,
            onPause: { [weak self] in
                guard let self = self else { return }
                self.delegate?.sceneManagerDidRequestPause(self)
            },
            onFinished: { [weak self] wave in
                guard let self = self else { return }
                self.delegate?.sceneManager(self, didFinishEndlessAtWave: wave)
            },
            onLaserFired: { [weak self] in
                guard let self = self else { return }
                self.delegate?.sceneManagerDidFireLaser(self)
            }
        )
        present(scene)
    }

    func presentGameOver(
        score: Int,
        bestScore: Int,
        coins: Int,
        didWin: Bool,
        nextLevelTitle: String,
        isNewRecord: Bool,
        result: LevelResult?
    ) {
        let scene = GameOverScene(size: canvasSize)
        scene.configure(
            score: score,
            bestScore: bestScore,
            coins: coins,
            didWin: didWin,
            nextLevelTitle: nextLevelTitle,
            isNewRecord: isNewRecord,
            result: result
        )
        scene.gameOverDelegate = self
        present(scene)
    }

    private var canvasSize: CGSize {
        let size = view?.bounds.size ?? .zero
        return size == .zero ? UIScreen.main.bounds.size : size
    }

    private func present(_ scene: SKScene) {
        guard let view = view else { return }
        scene.scaleMode = .resizeFill
        view.presentScene(scene, transition: SKTransition.fade(withDuration: transitionDuration))
        currentScene = scene
        AudioService.sceneProvider = { [weak self] in self?.currentScene }
    }
}

extension SceneManager: MainMenuSceneDelegate {
    func mainMenuSceneDidTapPlay(_ scene: MainMenuScene, selectedLevelID: String) {
        delegate?.sceneManagerDidRequestPlay(self, levelID: selectedLevelID)
    }

    func mainMenuSceneDidTapEndless(_ scene: MainMenuScene) {
        delegate?.sceneManagerDidRequestEndless(self)
    }

    func mainMenuSceneDidTapUpgrades(_ scene: MainMenuScene) {
        delegate?.sceneManagerDidRequestUpgrades(self, fromGameOver: false)
    }

    func mainMenuSceneDidTapSettings(_ scene: MainMenuScene) {
        delegate?.sceneManagerDidRequestSettings(self)
    }

    func mainMenuSceneDidTapClaimDailyChallenge(_ scene: MainMenuScene) {
        delegate?.sceneManagerDidRequestClaimDailyChallenge(self)
    }
}

extension SceneManager: GameOverSceneDelegate {
    func gameOverSceneDidTapNextLevel(_ scene: GameOverScene) {
        delegate?.sceneManagerDidRequestNextLevel(self)
    }

    func gameOverSceneDidTapUpgrades(_ scene: GameOverScene) {
        delegate?.sceneManagerDidRequestUpgrades(self, fromGameOver: true)
    }

    func gameOverSceneDidTapRestart(_ scene: GameOverScene) {
        delegate?.sceneManagerDidRequestRestart(self)
    }

    func gameOverSceneDidTapMenu(_ scene: GameOverScene) {
        delegate?.sceneManagerDidRequestMenu(self)
    }
}

extension SceneManager: UpgradesSceneDelegate {
    func upgradesScene(_ scene: UpgradesScene, didPurchaseUpgrade upgrade: UpgradeType) -> Bool {
        delegate?.sceneManager(self, didPurchaseUpgrade: upgrade) ?? false
    }

    func upgradesSceneDidTapBack(_ scene: UpgradesScene) {
        delegate?.sceneManagerDidRequestBackFromUpgrades(self)
    }
}
