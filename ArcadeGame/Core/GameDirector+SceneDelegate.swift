//
//  GameDirector+SceneDelegate.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import SpriteKit
import GameplayKit

extension GameDirector: SceneManagerDelegate {

    func sceneManagerDidRequestClaimDailyChallenge(_ manager: SceneManager) {
        if saveManager.claimDailyChallengeReward() {
            audioService.play(.coinCollected)
            hapticsService.notification(.success)
            presentMenu()
        } else {
            hapticsService.impact(.light)
        }
    }

    func sceneManagerDidRequestPlay(_ manager: SceneManager, levelID: String) {
        isPlayingEndless = false
        tookDamageThisRun = false
        currentLevelID = levelID
        currentScore = 0
        comboMultiplier = 1
        audioService.play(.menuSelection)
        hapticsService.impact(.medium)
        startLevel(id: levelID, keepRunProgress: false)
    }

    func sceneManagerDidRequestEndless(_ manager: SceneManager) {
        isPlayingEndless = true
        tookDamageThisRun = false
        currentScore = 0
        runStartScore = 0
        comboMultiplier = 1
        audioService.play(.levelStarted)
        hapticsService.impact(.medium)
        stateMachine.enter(PlayingState.self)
        sceneManager.presentEndless(
            playerStats: saveManager.effectivePlayerStats(),
            stateMachine: stateMachine
        )
        if let endlessScene = sceneManager.currentScene as? EndlessScene {
            endlessScene.onBonusScoreEarned = { [weak self] points, pos in
                self?.awardPoints(points, at: pos)
            }
        }
    }

    func sceneManagerDidRequestUpgrades(_ manager: SceneManager, fromGameOver: Bool) {
        upgradesOpenedFromGameOver = fromGameOver
        audioService.play(.menuSelection)
        hapticsService.impact(.light)
        sceneManager.presentUpgrades(coins: saveManager.coins, upgrades: saveManager.upgrades)
    }

    func sceneManagerDidRequestBackFromUpgrades(_ manager: SceneManager) {
        audioService.play(.menuSelection)
        hapticsService.impact(.light)
        if upgradesOpenedFromGameOver, let summary = lastRoundSummary {
            presentGameOver(from: summary)
        } else {
            stateMachine.enter(MenuState.self)
            presentMenu()
        }
    }

    func sceneManagerDidRequestNextLevel(_ manager: SceneManager) {
        isPlayingEndless = false
        tookDamageThisRun = false
        currentLevelID = Balance.nextLevelID(after: currentLevelID)
        audioService.play(.menuSelection)
        hapticsService.impact(.medium)
        startLevel(id: currentLevelID, keepRunProgress: true)
    }

    func sceneManagerDidRequestSettings(_ manager: SceneManager) {
        audioService.play(.menuSelection)
        hapticsService.impact(.light)
        sceneManager.presentSettingsOverlay(
            saveManager: saveManager,
            audioService: audioService,
            hapticsService: hapticsService
        )
    }

    func sceneManagerDidRequestRestart(_ manager: SceneManager) {
        if isPlayingEndless { sceneManagerDidRequestEndless(manager); return }
        tookDamageThisRun = false
        currentScore = 0
        comboMultiplier = 1
        audioService.play(.menuSelection)
        hapticsService.impact(.medium)
        startLevel(id: currentLevelID, keepRunProgress: false)
    }

    func sceneManagerDidRequestMenu(_ manager: SceneManager) {
        isPlayingEndless = false
        audioService.play(.menuSelection)
        stateMachine.enter(MenuState.self)
        presentMenu()
    }

    func sceneManagerDidRequestPause(_ manager: SceneManager) {
        hapticsService.impact(.light)
        if stateMachine.currentState is PlayingState {
            stateMachine.enter(PausedState.self)
        } else if stateMachine.currentState is PausedState {
            stateMachine.enter(PlayingState.self)
        }
    }

    func sceneManagerDidFireLaser(_ manager: SceneManager) {
        audioService.play(.laserFired)
    }

    func sceneManager(_ manager: SceneManager, didPurchaseUpgrade upgrade: UpgradeType) -> Bool {
        let purchased = saveManager.purchase(upgrade)
        if purchased {
            audioService.play(.coinCollected)
            hapticsService.notification(.success)
            (sceneManager.currentScene as? UpgradesScene)?.refresh(
                coins: saveManager.coins,
                upgrades: saveManager.upgrades
            )
        } else {
            hapticsService.impact(.light)
        }
        return purchased
    }

    func sceneManager(_ manager: SceneManager, didFinishEndlessAtWave wave: Int) {
        audioService.play(.levelFailed)
        hapticsService.gameOver()
        saveManager.addCoins(currentScore)
        let (bestScore, isNewRecord) = updateHighScore()

        var waveMission = LevelMission(type: .destroyEnemies(max(1, wave)))
        waveMission.progress = wave
        let endlessResult = LevelResult(
            levelID: "endless",
            score: currentScore,
            missionsCompleted: min(3, wave / 2),
            stars: min(3, wave / 3),
            missions: [waveMission]
        )
        finishRound(with: RoundSummary(
            score: currentScore,
            bestScore: bestScore,
            didWin: false,
            nextLevelTitle: "OLEADA \(wave)",
            isNewRecord: isNewRecord,
            result: endlessResult
        ))
    }

    func sceneManager(
        _ manager: SceneManager,
        didFinishLevelWithRemainingTime remaining: TimeInterval,
        result: LevelResult
    ) {
        let didWin = remaining > 0
        let nextID = Balance.nextLevelID(after: currentLevelID)

        if didWin {
            currentScore += Balance.levelCompletionBonus + Int(remaining) * Balance.scorePerSecondRemaining
            audioService.play(.levelCompleted)
            hapticsService.notification(.success)
            if !tookDamageThisRun {
                updateDailyChallenge(for: "Completa 3 niveles sin daño", increment: 1)
            }
            saveManager.saveStars(result.stars, for: currentLevelID)
            if Balance.levelNumber(from: nextID) > Balance.levelNumber(from: saveManager.unlockedLevelID) {
                saveManager.unlockLevel(nextID)
            }
        } else {
            audioService.play(.levelFailed)
            hapticsService.gameOver()
        }

        saveManager.addCoins(max(0, currentScore - runStartScore))
        let (bestScore, isNewRecord) = updateHighScore()
        let finalResult = LevelResult(
            levelID: result.levelID,
            score: currentScore,
            missionsCompleted: result.missionsCompleted,
            stars: result.stars,
            missions: result.missions
        )
        finishRound(with: RoundSummary(
            score: currentScore,
            bestScore: bestScore,
            didWin: didWin,
            nextLevelTitle: Balance.displayName(for: nextID),
            isNewRecord: isNewRecord,
            result: finalResult
        ))
    }

    private func updateHighScore() -> (bestScore: Int, isNewRecord: Bool) {
        let previousBest = saveManager.loadHighScore()
        let isNewRecord = currentScore > previousBest && currentScore > 0
        if isNewRecord { saveManager.saveHighScore(currentScore) }
        return (max(previousBest, currentScore), isNewRecord)
    }

    private func finishRound(with summary: RoundSummary) {
        lastRoundSummary = summary
        stateMachine.enter(GameOverState.self)
        presentGameOver(from: summary)
    }

    private func presentGameOver(from summary: RoundSummary) {
        sceneManager.presentGameOver(
            score: summary.score,
            bestScore: summary.bestScore,
            coins: saveManager.coins,
            didWin: summary.didWin,
            nextLevelTitle: summary.nextLevelTitle,
            isNewRecord: summary.isNewRecord,
            result: summary.result
        )
    }
}
