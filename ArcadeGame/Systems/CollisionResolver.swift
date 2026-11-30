import SpriteKit
import GameplayKit

enum CollisionResolver {

    struct PendingContact {
        let entityA: GKEntity
        let entityB: GKEntity
        let categoryA: PhysicsCategory
        let categoryB: PhysicsCategory
    }

    static var onScoreEarned: ((Int, CGPoint) -> Void)?
    static var onCoinCollected: (() -> Void)?
    static var onPlayerDamaged: (() -> Void)?
    static var onEnemyDestroyed: ((CGPoint) -> Void)?
    static var onPowerUpCollected: ((PowerUpKind, CGPoint) -> Void)?

    private static var pendingContacts: [PendingContact] = []
    private static var pendingRemovals: Set<GKEntity> = []

    static func enqueue(_ contact: SKPhysicsContact) {
        guard let entityA = contact.bodyA.node?.entity,
              let entityB = contact.bodyB.node?.entity else { return }

        let event = PendingContact(
            entityA: entityA,
            entityB: entityB,
            categoryA: PhysicsCategory(rawValue: contact.bodyA.categoryBitMask),
            categoryB: PhysicsCategory(rawValue: contact.bodyB.categoryBitMask)
        )
        pendingContacts.append(event)
    }

    static func processPendingEvents() {
        guard !pendingContacts.isEmpty else { return }
        let batch = pendingContacts
        pendingContacts.removeAll()

        for contact in batch {
            resolve(contact)
        }
    }

    static func drainRemovals() -> [GKEntity] {
        guard !pendingRemovals.isEmpty else { return [] }
        let drained = Array(pendingRemovals)
        pendingRemovals.removeAll()
        return drained
    }

    static func reset() {
        pendingContacts.removeAll()
        pendingRemovals.removeAll()
    }

    private static func resolve(_ contact: PendingContact) {
        if let pair = order(contact, first: .player, second: .coin) {
            handlePlayerCoin(player: pair.0, coin: pair.1)
        } else if let pair = order(contact, first: .player, second: .enemy) {
            handlePlayerEnemy(player: pair.0, enemy: pair.1)
        } else if let pair = order(contact, first: .player, second: .enemyProjectile) {
            handlePlayerEnemyProjectile(player: pair.0, projectile: pair.1)
        } else if let pair = order(contact, first: .projectile, second: .enemy) {
            handleProjectileEnemy(projectile: pair.0, enemy: pair.1)
        } else if let pair = order(contact, first: .player, second: .powerUp) {
            handlePlayerPowerUp(player: pair.0, powerUp: pair.1)
        }
    }

    private static func order(
        _ contact: PendingContact,
        first: PhysicsCategory,
        second: PhysicsCategory
    ) -> (GKEntity, GKEntity)? {
        if contact.categoryA.contains(first), contact.categoryB.contains(second) {
            return (contact.entityA, contact.entityB)
        }
        if contact.categoryB.contains(first), contact.categoryA.contains(second) {
            return (contact.entityB, contact.entityA)
        }
        return nil
    }

    private static func handlePlayerCoin(player: GKEntity, coin: GKEntity) {
        guard !pendingRemovals.contains(coin) else { return }
        pendingRemovals.insert(coin)
        let pos = coin.component(ofType: SpriteComponent.self)?.position ?? .zero
        onScoreEarned?(Balance.coinScore, pos)
        onCoinCollected?()
    }

    private static func handlePlayerEnemy(player: GKEntity, enemy: GKEntity) {
        player.component(ofType: HealthComponent.self)?.takeDamage(Balance.enemyDamage)
        onPlayerDamaged?()
    }

    private static func handlePlayerEnemyProjectile(player: GKEntity, projectile: GKEntity) {
        guard !pendingRemovals.contains(projectile) else { return }
        pendingRemovals.insert(projectile)
        player.component(ofType: HealthComponent.self)?.takeDamage(Balance.enemyDamage)
        onPlayerDamaged?()
    }

    private static func handlePlayerPowerUp(player: GKEntity, powerUp: GKEntity) {
        guard !pendingRemovals.contains(powerUp),
              let item = powerUp as? PowerUpEntity else { return }
        pendingRemovals.insert(powerUp)
        let pos = item.component(ofType: SpriteComponent.self)?.position ?? .zero

        if item.kind == .shieldRepair {
            player.component(ofType: HealthComponent.self)?.heal(1)
        }

        onScoreEarned?(Balance.powerUpScore, pos)
        onPowerUpCollected?(item.kind, pos)
    }

    private static func handleProjectileEnemy(projectile: GKEntity, enemy: GKEntity) {
        guard !pendingRemovals.contains(projectile),
              !pendingRemovals.contains(enemy) else { return }

        pendingRemovals.insert(projectile)

        if let enemySprite = enemy.component(ofType: SpriteComponent.self)?.node {
            let flash = SKAction.sequence([
                SKAction.colorize(with: .white, colorBlendFactor: 0.9, duration: 0.05),
                SKAction.colorize(withColorBlendFactor: 0.0, duration: 0.08)
            ])
            enemySprite.run(flash)
        }

        if let health = enemy.component(ofType: HealthComponent.self) {
            health.takeDamage(Balance.projectileDamage)
            if health.isDead {
                pendingRemovals.insert(enemy)
                let pos = enemy.component(ofType: SpriteComponent.self)?.position ?? .zero
                let reward: Int
                if let boss = enemy as? BossEntity {
                    reward = boss.scoreReward
                } else if let standard = enemy as? EnemyEntity {
                    reward = standard.scoreReward
                } else {
                    reward = Balance.enemyKillScore
                }
                onScoreEarned?(reward, pos)
                onEnemyDestroyed?(pos)
            }
        }
    }
}
