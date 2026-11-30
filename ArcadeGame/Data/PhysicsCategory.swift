struct PhysicsCategory: OptionSet {
    let rawValue: UInt32

    static let none:            PhysicsCategory = []
    static let player          = PhysicsCategory(rawValue: 1 << 0)
    static let enemy           = PhysicsCategory(rawValue: 1 << 1)
    static let ground          = PhysicsCategory(rawValue: 1 << 2)
    static let coin            = PhysicsCategory(rawValue: 1 << 3)
    static let projectile      = PhysicsCategory(rawValue: 1 << 4)
    static let powerUp         = PhysicsCategory(rawValue: 1 << 5)
    static let enemyProjectile = PhysicsCategory(rawValue: 1 << 6)
}
