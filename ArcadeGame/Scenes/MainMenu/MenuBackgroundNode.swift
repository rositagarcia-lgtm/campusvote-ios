//
//  MenuBackgroundNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

final class MenuBackgroundNode: SKNode {

    func configure(for size: CGSize) {
        removeAllChildren()
        addGrid(size: size)
        addTopGlow(size: size)
        addAmbientParticles(size: size)
    }

    private func addGrid(size: CGSize) {
        let gridPath = CGMutablePath()
        let step: CGFloat = 44
        for x in stride(from: 0, through: size.width, by: step) {
            gridPath.move(to: CGPoint(x: x, y: 0))
            gridPath.addLine(to: CGPoint(x: x, y: size.height))
        }
        for y in stride(from: 0, through: size.height, by: step) {
            gridPath.move(to: CGPoint(x: 0, y: y))
            gridPath.addLine(to: CGPoint(x: size.width, y: y))
        }
        let grid = SKShapeNode(path: gridPath)
        grid.strokeColor = SKColor.white.withAlphaComponent(0.03)
        grid.lineWidth = 1
        addChild(grid)
    }

    private func addTopGlow(size: CGSize) {
        let topGlow = SKShapeNode(circleOfRadius: size.width * 0.65)
        topGlow.fillColor = MenuTheme.accentCyan.withAlphaComponent(0.06)
        topGlow.strokeColor = .clear
        topGlow.position = CGPoint(x: size.width * 0.5, y: size.height * 0.88)
        addChild(topGlow)
    }

    private func addAmbientParticles(size: CGSize) {
        let colors = [MenuTheme.accentCyan, MenuTheme.accentMagenta, .white]
        for _ in 0..<18 {
            let dot = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.2...2.6))
            dot.fillColor = (colors.randomElement() ?? .white).withAlphaComponent(0.25)
            dot.strokeColor = .clear
            dot.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            let driftUp = SKAction.moveBy(
                x: CGFloat.random(in: -12...12),
                y: CGFloat.random(in: 28...55),
                duration: Double.random(in: 4...7)
            )
            let reset = SKAction.run { [weak dot] in
                guard let dot else { return }
                if dot.position.y > size.height + 10 {
                    dot.position = CGPoint(x: CGFloat.random(in: 0...size.width), y: -10)
                }
            }
            dot.run(.repeatForever(.sequence([driftUp, reset])))
            dot.run(.repeatForever(.sequence([
                .fadeAlpha(to: 0.05, duration: 2.5),
                .fadeAlpha(to: 0.30, duration: 2.5)
            ])))
            addChild(dot)
        }
    }
}
