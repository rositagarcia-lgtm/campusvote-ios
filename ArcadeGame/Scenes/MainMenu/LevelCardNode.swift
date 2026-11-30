//
//  LevelCardNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import UIKit

final class LevelCardNode: SKNode, InteractiveControl {
    private let cardSize: CGSize
    private let bgNode: SKShapeNode
    private let isUnlocked: Bool
    private let action: () -> Void

    init(
        size: CGSize,
        levelNumber: Int,
        stars: Int,
        isUnlocked: Bool,
        isSelected: Bool,
        action: @escaping () -> Void
    ) {
        self.cardSize = size
        self.isUnlocked = isUnlocked
        self.action = action
        self.bgNode = SKShapeNode(rectOf: size, cornerRadius: 14)
        super.init()

        addChild(bgNode)

        let numLabel = SKLabelNode(fontNamed: MenuTheme.fontBold)
        numLabel.text = String(format: "NIVEL %02d", levelNumber)
        numLabel.fontSize = 12
        numLabel.fontColor = isUnlocked ? MenuTheme.textPrimary : MenuTheme.textMuted
        numLabel.position = CGPoint(x: 0, y: 12)
        bgNode.addChild(numLabel)

        if isUnlocked {
            addStars(count: stars)
        } else if let lockTex = SFSymbolRenderer.texture(
            name: "lock.fill",
            pointSize: 13,
            weight: .semibold,
            color: UIColor.white.withAlphaComponent(0.28)
        ) {
            let lock = SKSpriteNode(texture: lockTex)
            lock.position = CGPoint(x: 0, y: -14)
            bgNode.addChild(lock)
        }

        setSelected(isSelected, animated: false)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setSelected(_ selected: Bool, animated: Bool) {
        bgNode.fillColor = selected
            ? MenuTheme.accentCyan.withAlphaComponent(0.18)
            : SKColor(red: 0.10, green: 0.12, blue: 0.19, alpha: isUnlocked ? 0.92 : 0.45)
        bgNode.strokeColor = selected
            ? MenuTheme.accentCyan
            : SKColor.white.withAlphaComponent(isUnlocked ? 0.12 : 0.06)
        bgNode.lineWidth = selected ? 1.8 : 1.0

        if animated {
            run(.sequence([
                .scale(to: selected ? 1.04 : 1.0, duration: 0.08),
                .scale(to: 1.0, duration: 0.10)
            ]))
        }
    }

    func hitTest(touch: UITouch, in scene: SKScene) -> Bool {
        let local = touch.location(in: self)
        let rect = CGRect(
            x: -cardSize.width * 0.5,
            y: -cardSize.height * 0.5,
            width: cardSize.width,
            height: cardSize.height
        )
        return rect.contains(local)
    }

    func setHighlighted(_ highlighted: Bool) {
        run(.scale(to: highlighted ? 0.95 : 1.0, duration: 0.08))
    }

    func triggerAction() { action() }

    private func addStars(count: Int) {
        let spacing: CGFloat = 15
        for i in 0..<3 {
            let filled = i < count
            let color: UIColor = filled ? MenuTheme.accentGold : UIColor.white.withAlphaComponent(0.24)
            if let tex = SFSymbolRenderer.texture(
                name: filled ? "star.fill" : "star",
                pointSize: 11,
                weight: .bold,
                color: color
            ) {
                let star = SKSpriteNode(texture: tex)
                star.position = CGPoint(x: CGFloat(i - 1) * spacing, y: -14)
                bgNode.addChild(star)
            }
        }
    }
}
