//
//  LevelScene+Gameplay.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit
import UIKit

extension LevelScene {

    override func update(_ currentTime: TimeInterval) {
        guard let level = level else { return }
        hud.setPausedOverlayVisible(stateMachine?.currentState is PausedState)
        guard stateMachine?.currentState is PlayingState else { time.reset(); return }

        let steps = time.advance(currentTime)
        for _ in 0..<steps {
            let scaledDt = time.fixedStep * worldTimeScale
            invulnerabilityTimer = max(0, invulnerabilityTimer - scaledDt)
            doubleWeaponTimer = max(0, doubleWeaponTimer - scaledDt)
            temporaryShieldTimer = max(0, temporaryShieldTimer - scaledDt)
            coinMagnetTimer = max(0, coinMagnetTimer - scaledDt)

            updatePowerUpAuras()
            updateCoinMagnet(dt: scaledDt)
            updateRegenerativeShield(dt: scaledDt)
            updateStarfield(dt: scaledDt)
            updateAutoFire(dt: scaledDt)
            updateBosses(dt: scaledDt)
            systems.forEach { $0.update(dt: scaledDt, entities: entities) }
            keepEnemiesInsideArena()
            cleanupOffscreenEntities()
            CollisionResolver.processPendingEvents()
            CollisionResolver.drainRemovals().forEach { scheduleRemoval($0) }
            flushPendingRemovals()
            elapsedTime += scaledDt

            if destroyedEnemiesCount >= totalEnemiesInLevel && !hasFinished {
                victoryDelayTimer += time.fixedStep
                if victoryDelayTimer >= 0.65 {
                    hasFinished = true
                    onFinished?(max(5, level.durationSeconds - elapsedTime), buildLevelResult(didWin: true))
                    return
                }
            }
        }

        if let health = playerEntity?.component(ofType: HealthComponent.self) {
            hud.updateHealth(health.currentHealth)
            if health.currentHealth > 2 {
                dangerSlowMoTriggered = false
            } else if health.currentHealth > 0 && !dangerSlowMoTriggered {
                triggerDangerSlowMotion()
            }
            if !hasFinished, health.isDead {
                hasFinished = true
                onFinished?(0, buildLevelResult(didWin: false))
            }
        }
    }

    func recordCoinCollected() { coinsCollectedCount += 1 }

    private func updateStarfield(dt: TimeInterval) {
        for child in starLayer.children {
            let speed: CGFloat = child.name == "star_fast" ? 95 : 42
            child.position.y -= speed * CGFloat(dt)
            if child.position.y < -5 {
                child.position.y = size.height + 5
                child.position.x = CGFloat.random(in: 0...max(1, size.width))
            }
        }
    }

    private func updatePowerUpAuras() {
        shieldAuraNode?.isHidden = temporaryShieldTimer <= 0
        shieldAuraNode?.alpha = (temporaryShieldTimer > 0 && temporaryShieldTimer < 1.2 && Int(temporaryShieldTimer * 10) % 2 == 0) ? 0.3 : 1.0
        magnetAuraNode?.isHidden = coinMagnetTimer <= 0
    }

    private func updateCoinMagnet(dt: TimeInterval) {
        guard coinMagnetTimer > 0,
              let playerPos = playerEntity?.component(ofType: SpriteComponent.self)?.position else { return }

        for entity in entities where entity is CoinEntity {
            guard let coinSprite = entity.component(ofType: SpriteComponent.self) else { continue }
            let dx = playerPos.x - coinSprite.position.x
            let dy = playerPos.y - coinSprite.position.y
            let distance = hypot(dx, dy)
            if distance > 1 && distance <= 200 {
                let step = 340 * CGFloat(dt)
                coinSprite.position.x += (dx / distance) * step
                coinSprite.position.y += (dy / distance) * step
            }
        }
    }

    private func updateRegenerativeShield(dt: TimeInterval) {
        guard playerStats.hasRegenerativeShield,
              let health = playerEntity?.component(ofType: HealthComponent.self),
              !health.isDead,
              health.currentHealth < health.maxHealth else {
            regenShieldTimer = 10.0
            return
        }
        regenShieldTimer -= dt
        if regenShieldTimer <= 0 {
            regenShieldTimer = 10.0
            health.heal(1)
            if let pos = playerEntity?.component(ofType: SpriteComponent.self)?.position {
                showFloatingText("+1 REGEN", color: SKColor(red: 0.22, green: 0.88, blue: 0.45, alpha: 1.0), at: pos)
            }
        }
    }

    private func updateBosses(dt: TimeInterval) {
        let playerPos = playerEntity?.component(ofType: SpriteComponent.self)?.position
        for entity in entities {
            guard let boss = entity as? BossEntity else { continue }
            boss.update(dt: dt, playerPosition: playerPos) { [weak self] origin, direction in
                self?.addEntity(EnemyProjectileEntity(position: origin, direction: direction))
            }
        }
    }

    private func updateAutoFire(dt: TimeInterval) {
        fireCooldown -= dt
        guard fireCooldown <= 0,
              let playerSprite = playerEntity?.component(ofType: SpriteComponent.self) else { return }

        fireCooldown = Balance.fireInterval
        let muzzleY = playerSprite.position.y + Balance.playerSize.height * 0.55
        if playerStats.hasPermanentDoubleShot || doubleWeaponTimer > 0 {
            addEntity(ProjectileEntity(position: CGPoint(x: playerSprite.position.x - 11, y: muzzleY)))
            addEntity(ProjectileEntity(position: CGPoint(x: playerSprite.position.x + 11, y: muzzleY)))
        } else {
            addEntity(ProjectileEntity(position: CGPoint(x: playerSprite.position.x, y: muzzleY)))
        }
        onLaserFired?()
    }

    private func cleanupOffscreenEntities() {
        let topBound = size.height + 40
        for entity in entities {
            guard let sprite = entity.component(ofType: SpriteComponent.self) else { continue }
            if entity is ProjectileEntity && sprite.position.y > topBound {
                scheduleRemoval(entity)
            } else if (entity is PowerUpEntity || entity is EnemyProjectileEntity || entity is CoinEntity) && sprite.position.y < -40 {
                scheduleRemoval(entity)
            }
        }
    }

    private func keepEnemiesInsideArena() {
        let margin: CGFloat = 28
        for entity in entities where entity is EnemyEntity || entity is BossEntity {
            guard let sprite = entity.component(ofType: SpriteComponent.self),
                  let movement = entity.component(ofType: MovementComponent.self) else { continue }
            var pos = sprite.position
            var dir = movement.direction

            if pos.x < margin { pos.x = margin; dir.dx = abs(dir.dx) }
            else if pos.x > size.width - margin { pos.x = size.width - margin; dir.dx = -abs(dir.dx) }

            if pos.y < 140 { pos.y = 140; dir.dy = abs(dir.dy) }
            else if pos.y > size.height - 95 { pos.y = size.height - 95; dir.dy = -abs(dir.dy) }

            sprite.position = pos
            movement.face(dir)
        }
    }

    private func buildLevelResult(didWin: Bool) -> LevelResult {
        guard let level = level else {
            return LevelResult(levelID: "", score: currentTrackedScore, missionsCompleted: 0, stars: 0, missions: [])
        }
        var evaluated = missions
        for i in evaluated.indices {
            switch evaluated[i].type {
            case .collectCoins: evaluated[i].progress = coinsCollectedCount
            case .destroyEnemies: evaluated[i].progress = destroyedEnemiesCount
            case .completeWithoutDamage: evaluated[i].progress = (didWin && !didTakeDamage) ? 1 : 0
            case .finishUnderTime(let maxSec): evaluated[i].progress = (didWin && elapsedTime <= maxSec) ? evaluated[i].target : 0
            }
        }
        return LevelResult(
            levelID: level.id,
            score: currentTrackedScore,
            missionsCompleted: didWin ? evaluated.filter(\.isCompleted).count : 0,
            stars: didWin ? evaluated.reduce(0) { $0 + $1.stars } : 0,
            missions: evaluated
        )
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        if stateMachine?.currentState is PausedState || nodes(at: location).contains(where: { $0.name == HUDNode.pauseButtonName }) {
            onPause?()
            return
        }
        guard stateMachine?.currentState is PlayingState,
              let playerSprite = playerEntity?.component(ofType: SpriteComponent.self) else { return }
        isDraggingPlayer = true
        touchOffset = CGPoint(x: playerSprite.position.x - location.x, y: playerSprite.position.y - location.y)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isDraggingPlayer,
              stateMachine?.currentState is PlayingState,
              let touch = touches.first,
              let playerSprite = playerEntity?.component(ofType: SpriteComponent.self) else { return }
        let loc = touch.location(in: self)
        let marginX = Balance.playerSize.width * 0.6
        playerSprite.position = CGPoint(
            x: min(max(loc.x + touchOffset.x, marginX), size.width - marginX),
            y: min(max(loc.y + touchOffset.y, 60), size.height - 110)
        )
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { isDraggingPlayer = false }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { isDraggingPlayer = false }
}
