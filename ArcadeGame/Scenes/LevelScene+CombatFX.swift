//
//  LevelScene+CombatFX.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit
import UIKit

extension LevelScene {

    static let sparkTexture: SKTexture = {
        let size = CGSize(width: 24, height: 24)
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            let colors = [UIColor.white.cgColor, UIColor.white.withAlphaComponent(0).cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                ctx.cgContext.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: size.width * 0.5, options: [])
            } else {
                UIColor.white.setFill()
                ctx.fill(CGRect(origin: .zero, size: size))
            }
        }
        return SKTexture(image: image)
    }()

    func didBegin(_ contact: SKPhysicsContact) {
        let a = PhysicsCategory(rawValue: contact.bodyA.categoryBitMask)
        let b = PhysicsCategory(rawValue: contact.bodyB.categoryBitMask)
        let isPlayerHit = (a.contains(.player) && (b.contains(.enemy) || b.contains(.enemyProjectile)))
                       || (b.contains(.player) && (a.contains(.enemy) || a.contains(.enemyProjectile)))
        let isCoinPickup = (a.contains(.player) && b.contains(.coin)) || (b.contains(.player) && a.contains(.coin))

        if isPlayerHit {
            guard invulnerabilityTimer <= 0, temporaryShieldTimer <= 0 else { return }
            didTakeDamage = true
            invulnerabilityTimer = 1.2
            doubleWeaponTimer = 0
            triggerDamageFeedback()
        } else if isCoinPickup {
            spawnCollectPulse(at: contact.contactPoint)
        }
        CollisionResolver.enqueue(contact)
    }

    func activatePowerUp(_ kind: PowerUpKind, at position: CGPoint) {
        switch kind {
        case .weaponBoost:
            doubleWeaponTimer = Balance.doubleFireDuration
            showFloatingText("DOBLE LÁSER", color: SKColor(red: 0.15, green: 0.88, blue: 1.0, alpha: 1.0), at: position)
        case .shieldRepair:
            showFloatingText("+1 ESCUDO", color: SKColor(red: 0.22, green: 0.88, blue: 0.45, alpha: 1.0), at: position)
        case .screenBomb:
            triggerScreenBomb(at: position)
        case .temporaryShield:
            temporaryShieldTimer = 5.0
            showFloatingText("ESCUDO 5s", color: SKColor(red: 0.15, green: 0.65, blue: 1.0, alpha: 1.0), at: position)
        case .coinMagnet:
            coinMagnetTimer = 8.0
            showFloatingText("IMÁN 8s", color: SKColor(red: 0.72, green: 0.28, blue: 1.0, alpha: 1.0), at: position)
        }
    }

    func triggerDangerSlowMotion() {
        dangerSlowMoTriggered = true
        physicsWorld.speed = 0.6
        worldTimeScale = 0.6
        if let pos = playerEntity?.component(ofType: SpriteComponent.self)?.position {
            showFloatingText("¡PELIGRO!", color: SKColor(red: 1.0, green: 0.25, blue: 0.35, alpha: 1.0), at: pos)
        }
        spawnScreenFlash(color: SKColor(red: 1.0, green: 0.15, blue: 0.25, alpha: 0.16), zPosition: 75, duration: 0.3)
        world.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            SKAction.run { [weak self] in self?.physicsWorld.speed = 1.0; self?.worldTimeScale = 1.0 }
        ]), withKey: "dangerSlowMo")
    }

    private func triggerScreenBomb(at origin: CGPoint) {
        showFloatingText("¡BOMBA NOVA!", color: SKColor(red: 0.98, green: 0.20, blue: 0.28, alpha: 1.0), at: origin)
        spawnScreenFlash(color: SKColor(red: 0.98, green: 0.20, blue: 0.28, alpha: 0.35), zPosition: 80, duration: 0.3)

        for entity in entities where !pendingRemoval.contains(entity) {
            if let enemy = entity as? EnemyEntity {
                let pos = enemy.component(ofType: SpriteComponent.self)?.position ?? origin
                scheduleRemoval(enemy)
                spawnEnemyExplosion(at: pos, allowDrop: false)
                onBonusScoreEarned?(enemy.scoreReward, pos)
            } else if let boss = entity as? BossEntity, let health = boss.component(ofType: HealthComponent.self) {
                let pos = boss.component(ofType: SpriteComponent.self)?.position ?? origin
                health.takeDamage(12)
                if health.isDead {
                    scheduleRemoval(boss)
                    spawnEnemyExplosion(at: pos, allowDrop: false)
                    onBonusScoreEarned?(boss.scoreReward, pos)
                }
            } else if entity is EnemyProjectileEntity {
                scheduleRemoval(entity)
            }
        }
    }

    func triggerDamageFeedback() {
        if let node = playerEntity?.component(ofType: SpriteComponent.self)?.node {
            spawnExplosion(at: node.position, color: SKColor(red: 0.15, green: 0.88, blue: 1.0, alpha: 1.0), count: 14)
            let blink = SKAction.sequence([SKAction.fadeAlpha(to: 0.25, duration: 0.1), SKAction.fadeAlpha(to: 1.0, duration: 0.1)])
            node.run(SKAction.repeat(blink, count: 6))
        }
        world.run(SKAction.sequence([
            SKAction.moveBy(x: -7, y: 4, duration: 0.04),
            SKAction.moveBy(x: 14, y: -8, duration: 0.04),
            SKAction.moveBy(x: -10, y: 6, duration: 0.04),
            SKAction.moveTo(x: 0, duration: 0.04)
        ]))
    }

    func showSectorBanner(title: String) {
        let isBossLevel = (level?.waves.contains { if case .boss = $0.pattern { return true }; return false }) ?? false
        let banner = SKLabelNode(fontNamed: "AvenirNext-Bold")
        banner.text = isBossLevel ? "⚠️ \(title) • JEFE FINAL ⚠️" : "\(title) • DESTRUYE \(totalEnemiesInLevel) DRONES"
        banner.fontSize = 18
        banner.fontColor = isBossLevel ? SKColor(red: 1.0, green: 0.80, blue: 0.15, alpha: 1.0) : SKColor(red: 0.15, green: 0.88, blue: 1.0, alpha: 1.0)
        banner.position = CGPoint(x: size.width * 0.5, y: size.height * 0.56)
        banner.zPosition = 90
        addChild(banner)
        banner.run(SKAction.sequence([SKAction.wait(forDuration: 1.35), SKAction.fadeOut(withDuration: 0.45), SKAction.removeFromParent()]))
    }

    private func spawnScreenFlash(color: SKColor, zPosition: CGFloat, duration: TimeInterval) {
        let flash = SKShapeNode(rectOf: size)
        flash.fillColor = color
        flash.strokeColor = .clear
        flash.position = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        flash.zPosition = zPosition
        addChild(flash)
        flash.run(SKAction.sequence([SKAction.fadeOut(withDuration: duration), SKAction.removeFromParent()]))
    }

    private func spawnCollectPulse(at point: CGPoint) {
        let ring = SKShapeNode(circleOfRadius: 8)
        ring.strokeColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 0.9)
        ring.fillColor = .clear
        ring.lineWidth = 2
        ring.position = point
        world.addChild(ring)
        ring.run(SKAction.sequence([SKAction.group([SKAction.scale(to: 2.8, duration: 0.25), SKAction.fadeOut(withDuration: 0.25)]), SKAction.removeFromParent()]))
    }

    func spawnExplosion(at point: CGPoint, color: SKColor, count: Int = 20) {
        let emitter = SKEmitterNode()
        emitter.particleTexture = Self.sparkTexture
        emitter.particleBirthRate = 800
        emitter.numParticlesToEmit = count
        emitter.particleLifetime = 0.4
        emitter.particleSpeed = 120
        emitter.particleSpeedRange = 60
        emitter.emissionAngleRange = .pi * 2
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1.0
        emitter.particleAlpha = 1.0
        emitter.particleAlphaSpeed = -2.2
        emitter.particleScale = 0.55
        emitter.particleScaleSpeed = -0.9
        emitter.particleBlendMode = .add
        emitter.position = point
        emitter.zPosition = 20
        world.addChild(emitter)
        emitter.run(SKAction.sequence([SKAction.wait(forDuration: 0.5), SKAction.removeFromParent()]))
    }

    func spawnEnemyExplosion(at point: CGPoint, allowDrop: Bool = true) {
        destroyedEnemiesCount += 1
        if let level = level {
            hud.updateWaveProgress(levelNumber: Balance.levelNumber(from: level.id), destroyed: min(destroyedEnemiesCount, totalEnemiesInLevel), total: totalEnemiesInLevel)
        }
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.strokeColor = SKColor(red: 0.96, green: 0.20, blue: 0.48, alpha: 1.0)
        ring.fillColor = SKColor(red: 0.96, green: 0.20, blue: 0.48, alpha: 0.30)
        ring.lineWidth = 2.5
        ring.position = point
        world.addChild(ring)
        ring.run(SKAction.sequence([SKAction.group([SKAction.scale(to: 3.4, duration: 0.28), SKAction.fadeOut(withDuration: 0.28)]), SKAction.removeFromParent()]))
        spawnExplosion(at: point, color: SKColor(red: 1.0, green: 0.38, blue: 0.22, alpha: 1.0), count: 24)

        guard allowDrop else { return }
        let coin = CoinEntity(position: point)
        coin.addComponent(MovementComponent(speed: 95, direction: CGVector(dx: 0, dy: -1)))
        addEntity(coin)
        if Double.random(in: 0...1) <= Balance.powerUpDropChance {
            addEntity(PowerUpEntity(kind: PowerUpKind.randomDrop(), position: point))
        }
    }

    func showFloatingText(_ text: String, color: SKColor = .white, at point: CGPoint) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = 15
        label.fontColor = color
        label.position = CGPoint(x: point.x, y: point.y + 12)
        label.zPosition = 85
        world.addChild(label)
        label.run(SKAction.sequence([SKAction.group([SKAction.moveBy(x: 0, y: 28, duration: 0.55), SKAction.fadeOut(withDuration: 0.55)]), SKAction.removeFromParent()]))
    }

    func refreshHUDScore(_ score: Int, combo: Int) {
        currentTrackedScore = score
        hud.updateScore(score)
        hud.updateCombo(combo)
        if combo >= 5 && combo > lastDisplayedCombo { showComboIndicator(combo) }
        lastDisplayedCombo = combo
    }

    func showComboIndicator(_ multiplier: Int) {
        guard multiplier >= 5 else { return }
        childNode(withName: "bigComboIndicator")?.removeFromParent()
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.name = "bigComboIndicator"
        label.text = "COMBO x\(multiplier)!"
        label.fontSize = 48
        label.fontColor = SKColor(red: 1.0, green: 0.82, blue: 0.18, alpha: 1.0)
        label.position = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        label.zPosition = 200
        addChild(label)
        let scale = SKAction.sequence([SKAction.scale(to: 1.3, duration: 0.1), SKAction.scale(to: 1.0, duration: 0.1)])
        label.run(SKAction.group([scale, SKAction.fadeOut(withDuration: 0.8)]))
        label.run(SKAction.sequence([SKAction.wait(forDuration: 1.0), SKAction.removeFromParent()]))
    }
}
