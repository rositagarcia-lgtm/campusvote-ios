//
//  MenuStatsBarNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

final class MenuStatsBarNode: SKNode {

    init(width: CGFloat, bestScore: Int, coins: Int) {
        super.init()

        let recordPill = makeStatPill(symbol: "trophy.fill", text: "\(bestScore)", tint: MenuTheme.accentCyan)
        recordPill.position = CGPoint(x: -width * 0.5 + 58, y: 0)
        addChild(recordPill)

        let coinsPill = makeStatPill(symbol: "circle.hexagongrid.fill", text: "\(coins)", tint: MenuTheme.accentGold)
        coinsPill.position = CGPoint(x: width * 0.5 - 58, y: 0)
        addChild(coinsPill)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func makeStatPill(symbol: String, text: String, tint: SKColor) -> SKNode {
        let pill = SKShapeNode(rectOf: CGSize(width: 116, height: 32), cornerRadius: 16)
        pill.fillColor = MenuTheme.surface
        pill.strokeColor = MenuTheme.borderSubtle
        pill.lineWidth = 1

        if let tex = SFSymbolRenderer.texture(name: symbol, pointSize: 13, weight: .bold, color: tint) {
            let icon = SKSpriteNode(texture: tex)
            icon.position = CGPoint(x: -36, y: 0)
            pill.addChild(icon)
        }

        let label = SKLabelNode(fontNamed: MenuTheme.fontBold)
        label.text = text
        label.fontSize = 13
        label.fontColor = MenuTheme.textPrimary
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .left
        label.position = CGPoint(x: -20, y: 0)
        pill.addChild(label)

        return pill
    }
}
