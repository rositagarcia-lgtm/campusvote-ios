//
//  UpgradeCardNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import UIKit

final class UpgradeCardNode: SKNode, InteractiveControl {
    private let cardSize: CGSize
    private let bgNode: SKShapeNode
    var onTap: (() -> Void)?

    init(
        size: CGSize,
        title: String,
        description: String,
        statusText: String,
        symbolName: String,
        cost: Int,
        isMaxed: Bool,
        canAfford: Bool
    ) {
        self.cardSize = size
        self.bgNode = SKShapeNode(rectOf: size, cornerRadius: 16)
        super.init()

        bgNode.fillColor = MenuTheme.surface
        bgNode.strokeColor = isMaxed
            ? MenuTheme.accentEmerald.withAlphaComponent(0.35)
            : (canAfford ? MenuTheme.accentCyan.withAlphaComponent(0.65) : MenuTheme.borderSubtle)
        bgNode.lineWidth = canAfford ? 1.4 : 1.0
        addChild(bgNode)

        let gloss = SKShapeNode(rectOf: CGSize(width: size.width - 24, height: 1), cornerRadius: 0.5)
        gloss.fillColor = SKColor.white.withAlphaComponent(0.12)
        gloss.strokeColor = .clear
        gloss.position = CGPoint(x: 0, y: size.height * 0.5 - 1.5)
        bgNode.addChild(gloss)

        addIcon(symbolName: symbolName, isMaxed: isMaxed, canAfford: canAfford)
        addLabels(title: title, description: description, statusText: statusText, isMaxed: isMaxed)
        addPriceBadge(cost: cost, isMaxed: isMaxed, canAfford: canAfford)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func addIcon(symbolName: String, isMaxed: Bool, canAfford: Bool) {
        let iconTint = isMaxed
            ? MenuTheme.accentEmerald
            : (canAfford ? MenuTheme.accentCyan : SKColor.white.withAlphaComponent(0.38))

        let iconBox = SKShapeNode(rectOf: CGSize(width: 44, height: 44), cornerRadius: 12)
        iconBox.fillColor = iconTint.withAlphaComponent(0.14)
        iconBox.strokeColor = iconTint.withAlphaComponent(0.30)
        iconBox.lineWidth = 1
        iconBox.position = CGPoint(x: -cardSize.width * 0.5 + 34, y: 0)
        bgNode.addChild(iconBox)

        if let tex = SFSymbolRenderer.texture(name: symbolName, pointSize: 18, weight: .bold, color: iconTint) {
            iconBox.addChild(SKSpriteNode(texture: tex))
        }
    }

    private func addLabels(title: String, description: String, statusText: String, isMaxed: Bool) {
        let textX = -cardSize.width * 0.5 + 68

        let titleLabel = SKLabelNode(fontNamed: MenuTheme.fontBold)
        titleLabel.text = title
        titleLabel.fontSize = 14
        titleLabel.fontColor = MenuTheme.textPrimary
        titleLabel.horizontalAlignmentMode = .left
        titleLabel.position = CGPoint(x: textX, y: 14)
        bgNode.addChild(titleLabel)

        let descLabel = SKLabelNode(fontNamed: MenuTheme.fontMedium)
        descLabel.text = description
        descLabel.fontSize = 11
        descLabel.fontColor = MenuTheme.textSecondary
        descLabel.horizontalAlignmentMode = .left
        descLabel.position = CGPoint(x: textX, y: -4)
        bgNode.addChild(descLabel)

        let statusLabel = SKLabelNode(fontNamed: MenuTheme.fontDemi)
        statusLabel.text = statusText.uppercased()
        statusLabel.fontSize = 10
        statusLabel.fontColor = isMaxed ? MenuTheme.accentEmerald : MenuTheme.accentCyan.withAlphaComponent(0.9)
        statusLabel.horizontalAlignmentMode = .left
        statusLabel.position = CGPoint(x: textX, y: -22)
        bgNode.addChild(statusLabel)
    }

    private func addPriceBadge(cost: Int, isMaxed: Bool, canAfford: Bool) {
        let badgeWidth: CGFloat = 76
        let badge = SKShapeNode(rectOf: CGSize(width: badgeWidth, height: 34), cornerRadius: 10)
        badge.position = CGPoint(x: cardSize.width * 0.5 - badgeWidth * 0.5 - 12, y: 0)
        badge.fillColor = isMaxed
            ? MenuTheme.accentEmerald.withAlphaComponent(0.18)
            : (canAfford ? MenuTheme.accentEmerald : SKColor.white.withAlphaComponent(0.06))
        badge.strokeColor = isMaxed ? MenuTheme.accentEmerald.withAlphaComponent(0.4) : .clear
        badge.lineWidth = 1
        bgNode.addChild(badge)

        if isMaxed, let checkTex = SFSymbolRenderer.texture(name: "checkmark", pointSize: 14, weight: .bold, color: MenuTheme.accentEmerald) {
            badge.addChild(SKSpriteNode(texture: checkTex))
        } else {
            let priceLabel = SKLabelNode(fontNamed: MenuTheme.fontBold)
            priceLabel.text = "\(cost)"
            priceLabel.fontSize = 13
            priceLabel.fontColor = canAfford ? MenuTheme.textPrimary : MenuTheme.textMuted
            priceLabel.verticalAlignmentMode = .center
            badge.addChild(priceLabel)
        }
    }

    func playDeniedShake() {
        run(.sequence([
            .moveBy(x: -6, y: 0, duration: 0.04),
            .moveBy(x: 12, y: 0, duration: 0.06),
            .moveBy(x: -6, y: 0, duration: 0.04)
        ]))
    }

    func hitTest(touch: UITouch, in scene: SKScene) -> Bool {
        let local = touch.location(in: self)
        let rect = CGRect(x: -cardSize.width * 0.5, y: -cardSize.height * 0.5, width: cardSize.width, height: cardSize.height)
        return rect.contains(local)
    }

    func setHighlighted(_ highlighted: Bool) {
        run(.group([
            .scale(to: highlighted ? 0.97 : 1.0, duration: 0.08),
            .fadeAlpha(to: highlighted ? 0.88 : 1.0, duration: 0.08)
        ]))
    }

    func triggerAction() { onTap?() }
}
