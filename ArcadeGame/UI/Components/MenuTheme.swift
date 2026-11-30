//
//  MenuTheme.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

enum MenuTheme {
    static let background = SKColor(red: 0.04, green: 0.05, blue: 0.09, alpha: 1.0)
    static let surface = SKColor(red: 0.10, green: 0.12, blue: 0.19, alpha: 0.92)
    static let surfaceHighlight = SKColor.white.withAlphaComponent(0.14)
    static let borderSubtle = SKColor.white.withAlphaComponent(0.10)

    static let accentCyan = SKColor(red: 0.18, green: 0.85, blue: 1.0, alpha: 1.0)
    static let accentEmerald = SKColor(red: 0.16, green: 0.82, blue: 0.52, alpha: 1.0)
    static let accentMagenta = SKColor(red: 0.95, green: 0.28, blue: 0.68, alpha: 1.0)
    static let accentGold = SKColor(red: 1.0, green: 0.80, blue: 0.22, alpha: 1.0)

    static let textPrimary = SKColor.white
    static let textSecondary = SKColor.white.withAlphaComponent(0.62)
    static let textMuted = SKColor.white.withAlphaComponent(0.32)

    static let fontBold = "AvenirNext-Bold"
    static let fontDemi = "AvenirNext-DemiBold"
    static let fontMedium = "AvenirNext-Medium"
}
