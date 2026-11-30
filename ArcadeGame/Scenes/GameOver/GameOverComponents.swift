//
//  UGameOverComponents.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

enum GameOverTheme {
    static let background = SKColor(red: 0.05, green: 0.07, blue: 0.12, alpha: 1.0)
    static let cardFill = SKColor(red: 0.09, green: 0.12, blue: 0.19, alpha: 0.94)
    static let cardStroke = SKColor.white.withAlphaComponent(0.11)
    static let surfaceSubtle = SKColor.white.withAlphaComponent(0.06)

    static let accentCyan = SKColor(red: 0.18, green: 0.85, blue: 1.0, alpha: 1.0)
    static let accentEmerald = SKColor(red: 0.16, green: 0.82, blue: 0.52, alpha: 1.0)
    static let accentCrimson = SKColor(red: 0.96, green: 0.28, blue: 0.44, alpha: 1.0)
    static let accentGold = SKColor(red: 1.0, green: 0.80, blue: 0.22, alpha: 1.0)

    static let textPrimary = SKColor.white
    static let textSecondary = SKColor.white.withAlphaComponent(0.58)
    static let textMuted = SKColor.white.withAlphaComponent(0.32)
}

enum GameOverComponents {

    static func makeBackgroundAtmosphere(size: CGSize, accent: SKColor, topY: CGFloat) -> SKNode {
        let container = SKNode()

        let glow = SKShapeNode(circleOfRadius: max(size.width * 0.55, 220))
        glow.fillColor = accent.withAlphaComponent(0.10)
        glow.strokeColor = .clear
        glow.position = CGPoint(x: size.width * 0.5, y: topY)
        glow.zPosition = -2
        container.addChild(glow)

        let stars: [(CGFloat, CGFloat, CGFloat)] = [
            (0.12, 0.88, 1.5), (0.85, 0.91, 1.8), (0.24, 0.72, 1.2),
            (0.78, 0.68, 1.4), (0.09, 0.45, 1.6), (0.92, 0.40, 1.3),
            (0.18, 0.18, 1.5), (0.84, 0.15, 1.7), (0.50, 0.95, 1.2)
        ]
        for (rx, ry, radius) in stars {
            let dot = SKShapeNode(circleOfRadius: radius)
            dot.fillColor = SKColor.white.withAlphaComponent(0.22)
            dot.strokeColor = .clear
            dot.position = CGPoint(x: size.width * rx, y: size.height * ry)
            dot.zPosition = -1
            container.addChild(dot)
        }
        return container
    }

    static func makeStatusPill(text: String, color: SKColor) -> SKNode {
        let container = SKNode()
        let pill = SKShapeNode(rectOf: CGSize(width: 148, height: 24), cornerRadius: 12)
        pill.fillColor = color.withAlphaComponent(0.14)
        pill.strokeColor = color.withAlphaComponent(0.45)
        pill.lineWidth = 1
        container.addChild(pill)

        let label = makeLabel(text, font: "AvenirNext-Bold", size: 10, color: color)
        container.addChild(label)
        return container
    }

    static func makeStarsRow(earned: Int) -> SKNode {
        let container = SKNode()
        for index in 0..<3 {
            let isEarned = index < earned
            let star = makeLabel(
                isEarned ? "★" : "☆",
                font: "AvenirNext-Bold",
                size: (index == 1) ? 44 : 36,
                color: isEarned ? GameOverTheme.accentGold : GameOverTheme.textMuted
            )
            star.position = CGPoint(x: CGFloat(index - 1) * 48, y: (index == 1) ? 6 : 0)
            container.addChild(star)

            if isEarned {
                star.setScale(0.2)
                star.alpha = 0
                let delay = SKAction.wait(forDuration: 0.12 + Double(index) * 0.12)
                let pop = SKAction.group([
                    .fadeIn(withDuration: 0.18),
                    .sequence([.scale(to: 1.22, duration: 0.16), .scale(to: 1.0, duration: 0.12)])
                ])
                star.run(.sequence([delay, pop]))
            }
        }
        return container
    }

    static func makeStatsCard(
        width: CGFloat,
        height: CGFloat,
        score: Int,
        bestScore: Int,
        coins: Int,
        isNewRecord: Bool
    ) -> SKNode {
        let card = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: 18)
        card.fillColor = GameOverTheme.cardFill
        card.strokeColor = GameOverTheme.cardStroke
        card.lineWidth = 1

        let divider = SKShapeNode(rectOf: CGSize(width: 1, height: height - 28))
        divider.fillColor = SKColor.white.withAlphaComponent(0.09)
        divider.strokeColor = .clear
        card.addChild(divider)

        let qx = width * 0.25
        let scoreTitle = makeLabel(
            isNewRecord ? "★ NUEVO RÉCORD" : "PUNTAJE",
            font: "AvenirNext-DemiBold",
            size: 10,
            color: isNewRecord ? GameOverTheme.accentGold : GameOverTheme.textSecondary
        )
        scoreTitle.position = CGPoint(x: -qx, y: 18)
        card.addChild(scoreTitle)

        let scoreValue = makeLabel("\(score)", font: "AvenirNext-Bold", size: 22, color: GameOverTheme.textPrimary)
        scoreValue.position = CGPoint(x: -qx, y: -6)
        card.addChild(scoreValue)

        if !isNewRecord && bestScore > 0 {
            let best = makeLabel("Mejor: \(bestScore)", font: "AvenirNext-Medium", size: 10, color: GameOverTheme.textMuted)
            best.position = CGPoint(x: -qx, y: -24)
            card.addChild(best)
        }

        let coinsTitle = makeLabel("MONEDAS", font: "AvenirNext-DemiBold", size: 10, color: GameOverTheme.textSecondary)
        coinsTitle.position = CGPoint(x: qx, y: 18)
        card.addChild(coinsTitle)

        let coinsValue = makeLabel("+\(coins)", font: "AvenirNext-Bold", size: 22, color: GameOverTheme.accentGold)
        coinsValue.position = CGPoint(x: qx, y: -6)
        card.addChild(coinsValue)
        return card
    }

    static func makeMissionsCard(
        missions: [LevelMission],
        didWin: Bool,
        width: CGFloat,
        height: CGFloat
    ) -> SKNode {
        let card = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: 16)
        card.fillColor = GameOverTheme.cardFill
        card.strokeColor = GameOverTheme.cardStroke
        card.lineWidth = 1

        let header = makeLabel("MISIONES DEL NIVEL", font: "AvenirNext-DemiBold", size: 10, color: GameOverTheme.textSecondary)
        header.horizontalAlignmentMode = .left
        header.position = CGPoint(x: -width * 0.5 + 16, y: height * 0.5 - 18)
        card.addChild(header)

        let startY = height * 0.5 - 42
        for (idx, mission) in missions.enumerated() {
            let done = didWin && mission.isCompleted
            let rowY = startY - CGFloat(idx) * 26

            let dot = SKShapeNode(circleOfRadius: 8)
            dot.fillColor = done ? GameOverTheme.accentEmerald.withAlphaComponent(0.20) : SKColor.white.withAlphaComponent(0.07)
            dot.strokeColor = done ? GameOverTheme.accentEmerald.withAlphaComponent(0.7) : SKColor.white.withAlphaComponent(0.18)
            dot.lineWidth = 1
            dot.position = CGPoint(x: -width * 0.5 + 24, y: rowY)
            dot.addChild(makeLabel(done ? "✓" : "✕", font: "AvenirNext-Bold", size: 9, color: done ? GameOverTheme.accentEmerald : GameOverTheme.textMuted))
            card.addChild(dot)

            let text = makeLabel(mission.descriptionText, font: "AvenirNext-Medium", size: 12, color: done ? GameOverTheme.textPrimary : GameOverTheme.textSecondary)
            text.horizontalAlignmentMode = .left
            text.position = CGPoint(x: -width * 0.5 + 40, y: rowY)
            card.addChild(text)
        }
        return card
    }

    static func makeButton(
        name: String,
        title: String,
        size: CGSize,
        fillColor: SKColor,
        strokeColor: SKColor,
        textColor: SKColor,
        isPrimary: Bool
    ) -> SKNode {
        let container = SKNode()
        container.name = name

        let bg = SKShapeNode(rectOf: size, cornerRadius: 14)
        bg.fillColor = fillColor
        bg.strokeColor = strokeColor
        bg.lineWidth = 1.2
        container.addChild(bg)

        if isPrimary {
            let gloss = SKShapeNode(rectOf: CGSize(width: size.width - 36, height: 1))
            gloss.fillColor = SKColor.white.withAlphaComponent(0.35)
            gloss.strokeColor = .clear
            gloss.position = CGPoint(x: 0, y: size.height * 0.5 - 1.5)
            container.addChild(gloss)
        }

        container.addChild(makeLabel(title, font: "AvenirNext-Bold", size: 14, color: textColor))
        return container
    }

    private static func makeLabel(_ text: String, font: String, size: CGFloat, color: SKColor) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: font)
        label.text = text
        label.fontSize = size
        label.fontColor = color
        label.verticalAlignmentMode = .center
        return label
    }
}
