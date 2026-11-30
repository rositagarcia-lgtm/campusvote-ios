//
//  ActionButtonNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import UIKit

final class ActionButtonNode: SKNode, InteractiveControl {
    enum Style {
        case primary(SKColor)
        case tinted(SKColor)
        case neutral
    }

    private let buttonSize: CGSize
    private let bgNode: SKShapeNode
    private let titleLabel: SKLabelNode
    private var iconNode: SKSpriteNode?
    private let iconSpacing: CGFloat = 8
    private let action: () -> Void

    init(
        size: CGSize,
        title: String,
        symbolName: String?,
        style: Style,
        fontSize: CGFloat = 15,
        cornerRadius: CGFloat = 16,
        action: @escaping () -> Void
    ) {
        self.buttonSize = size
        self.action = action
        self.bgNode = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        self.titleLabel = SKLabelNode(fontNamed: MenuTheme.fontBold)
        super.init()

        let textColor = configureStyle(style)
        addChild(bgNode)

        let gloss = SKShapeNode(rectOf: CGSize(width: size.width - 18, height: 1), cornerRadius: 0.5)
        gloss.fillColor = SKColor.white.withAlphaComponent(0.22)
        gloss.strokeColor = .clear
        gloss.position = CGPoint(x: 0, y: size.height * 0.5 - 1.5)
        bgNode.addChild(gloss)

        titleLabel.text = title
        titleLabel.fontSize = fontSize
        titleLabel.fontColor = textColor
        titleLabel.verticalAlignmentMode = .center
        bgNode.addChild(titleLabel)

        if let symbolName,
           let tex = SFSymbolRenderer.texture(name: symbolName, pointSize: fontSize, weight: .bold, color: textColor) {
            let icon = SKSpriteNode(texture: tex)
            bgNode.addChild(icon)
            self.iconNode = icon
        }

        layoutContent()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func updateTitle(_ newTitle: String) {
        titleLabel.text = newTitle
        layoutContent()
    }

    func hitTest(touch: UITouch, in scene: SKScene) -> Bool {
        let local = touch.location(in: self)
        let rect = CGRect(
            x: -buttonSize.width * 0.5,
            y: -buttonSize.height * 0.5,
            width: buttonSize.width,
            height: buttonSize.height
        )
        return rect.contains(local)
    }

    func setHighlighted(_ highlighted: Bool) {
        run(.group([
            .scale(to: highlighted ? 0.96 : 1.0, duration: 0.08),
            .fadeAlpha(to: highlighted ? 0.85 : 1.0, duration: 0.08)
        ]))
    }

    func triggerAction() { action() }

    private func configureStyle(_ style: Style) -> SKColor {
        switch style {
        case .primary(let color):
            bgNode.fillColor = color
            bgNode.strokeColor = SKColor.white.withAlphaComponent(0.28)
            bgNode.lineWidth = 1
            return .white
        case .tinted(let color):
            bgNode.fillColor = color.withAlphaComponent(0.16)
            bgNode.strokeColor = color.withAlphaComponent(0.55)
            bgNode.lineWidth = 1.2
            return color
        case .neutral:
            bgNode.fillColor = SKColor.white.withAlphaComponent(0.08)
            bgNode.strokeColor = SKColor.white.withAlphaComponent(0.16)
            bgNode.lineWidth = 1
            return .white
        }
    }

    private func layoutContent() {
        if let icon = iconNode {
            let totalWidth = icon.size.width + iconSpacing + titleLabel.frame.width
            icon.position = CGPoint(x: -totalWidth * 0.5 + icon.size.width * 0.5, y: 0)
            titleLabel.horizontalAlignmentMode = .left
            titleLabel.position = CGPoint(x: icon.position.x + icon.size.width * 0.5 + iconSpacing, y: 0)
        } else {
            titleLabel.horizontalAlignmentMode = .center
            titleLabel.position = .zero
        }
    }
}
