//
//  GameOverActionsNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

enum GameOverActionID: String {
    case next = "btn_next"
    case upgrades = "btn_upgrades"
    case restart = "btn_restart"
    case menu = "btn_menu"
}

final class GameOverActionsNode: SKNode {

    var onAction: ((GameOverActionID) -> Void)?
    private var buttons: [GameOverActionID: SKNode] = [:]
    private var pressedID: GameOverActionID?

    @discardableResult
    func configure(didWin: Bool, nextLevelTitle: String, contentWidth: CGFloat) -> CGFloat {
        removeAllChildren()
        buttons.removeAll()
        pressedID = nil

        let spacing: CGFloat = 12
        var cursorY: CGFloat = 0

        if didWin {
            addButton(
                id: .next,
                title: "SIGUIENTE: \(nextLevelTitle.uppercased())  →",
                size: CGSize(width: contentWidth, height: 50),
                position: CGPoint(x: 0, y: cursorY - 25),
                fill: GameOverTheme.accentCyan,
                stroke: SKColor.white.withAlphaComponent(0.32),
                text: SKColor(red: 0.04, green: 0.08, blue: 0.14, alpha: 1.0),
                isPrimary: true
            )
        } else {
            addButton(
                id: .restart,
                title: "REINTENTAR",
                size: CGSize(width: contentWidth, height: 50),
                position: CGPoint(x: 0, y: cursorY - 25),
                fill: GameOverTheme.accentEmerald,
                stroke: SKColor.white.withAlphaComponent(0.28),
                text: .white,
                isPrimary: true
            )
        }
        cursorY -= (50 + spacing)

        addButton(
            id: .upgrades,
            title: "★  TIENDA DE MEJORAS",
            size: CGSize(width: contentWidth, height: 48),
            position: CGPoint(x: 0, y: cursorY - 24),
            fill: GameOverTheme.accentGold.withAlphaComponent(0.14),
            stroke: GameOverTheme.accentGold.withAlphaComponent(0.65),
            text: GameOverTheme.accentGold,
            isPrimary: false
        )
        cursorY -= (48 + spacing)

        if didWin {
            let halfWidth = (contentWidth - spacing) * 0.5
            let offsetX = halfWidth * 0.5 + spacing * 0.5
            addButton(
                id: .restart,
                title: "REINTENTAR",
                size: CGSize(width: halfWidth, height: 46),
                position: CGPoint(x: -offsetX, y: cursorY - 23),
                fill: GameOverTheme.surfaceSubtle,
                stroke: GameOverTheme.cardStroke,
                text: GameOverTheme.textPrimary,
                isPrimary: false
            )
            addButton(
                id: .menu,
                title: "MENÚ",
                size: CGSize(width: halfWidth, height: 46),
                position: CGPoint(x: offsetX, y: cursorY - 23),
                fill: GameOverTheme.surfaceSubtle,
                stroke: GameOverTheme.cardStroke,
                text: GameOverTheme.textSecondary,
                isPrimary: false
            )
        } else {
            addButton(
                id: .menu,
                title: "MENÚ PRINCIPAL",
                size: CGSize(width: contentWidth, height: 46),
                position: CGPoint(x: 0, y: cursorY - 23),
                fill: GameOverTheme.surfaceSubtle,
                stroke: GameOverTheme.cardStroke,
                text: GameOverTheme.textSecondary,
                isPrimary: false
            )
        }

        return abs(cursorY - 46)
    }

    private func addButton(
        id: GameOverActionID,
        title: String,
        size: CGSize,
        position: CGPoint,
        fill: SKColor,
        stroke: SKColor,
        text: SKColor,
        isPrimary: Bool
    ) {
        let button = GameOverComponents.makeButton(
            name: id.rawValue,
            title: title,
            size: size,
            fillColor: fill,
            strokeColor: stroke,
            textColor: text,
            isPrimary: isPrimary
        )
        button.position = position
        addChild(button)
        buttons[id] = button
    }

    // MARK: - Touch Handling
    private func buttonID(at pointInSelf: CGPoint) -> GameOverActionID? {
        for (id, node) in buttons where node.calculateAccumulatedFrame().contains(pointInSelf) {
            return id
        }
        return nil
    }

    func handleTouchBegan(at pointInSelf: CGPoint) {
        guard let id = buttonID(at: pointInSelf), let node = buttons[id] else { return }
        pressedID = id
        node.run(.scale(to: 0.96, duration: 0.08))
    }

    func handleTouchEnded(at pointInSelf: CGPoint) {
        guard let id = pressedID, let node = buttons[id] else { return }
        pressedID = nil
        node.run(.scale(to: 1.0, duration: 0.1))
        if buttonID(at: pointInSelf) == id {
            onAction?(id)
        }
    }

    func handleTouchCancelled() {
        if let id = pressedID, let node = buttons[id] {
            node.run(.scale(to: 1.0, duration: 0.1))
        }
        pressedID = nil
    }
}
