//
//  MenuActionPanelNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

final class MenuActionPanelNode: SKNode {
    private(set) var controls: [InteractiveControl] = []
    private let playButton: ActionButtonNode

    init(
        contentWidth: CGFloat,
        playTitle: String,
        onPlay: @escaping () -> Void,
        onEndless: @escaping () -> Void,
        onUpgrades: @escaping () -> Void,
        onSettings: @escaping () -> Void
    ) {
        self.playButton = ActionButtonNode(
            size: CGSize(width: contentWidth, height: 56),
            title: playTitle,
            symbolName: "play.fill",
            style: .primary(MenuTheme.accentEmerald),
            action: onPlay
        )
        super.init()

        let secondaryY: CGFloat = 26
        let endlessY = secondaryY + 60
        let playY = endlessY + 66

        playButton.position = CGPoint(x: 0, y: playY)
        addChild(playButton)

        let endlessBtn = ActionButtonNode(
            size: CGSize(width: contentWidth, height: 48),
            title: "MODO ENDLESS",
            symbolName: "infinity",
            style: .tinted(MenuTheme.accentMagenta),
            action: onEndless
        )
        endlessBtn.position = CGPoint(x: 0, y: endlessY)
        addChild(endlessBtn)

        let gap: CGFloat = 12
        let halfWidth = (contentWidth - gap) * 0.5

        let upgradesBtn = ActionButtonNode(
            size: CGSize(width: halfWidth, height: 46),
            title: "MEJORAS",
            symbolName: "bolt.fill",
            style: .tinted(MenuTheme.accentCyan),
            action: onUpgrades
        )
        upgradesBtn.position = CGPoint(x: -halfWidth * 0.5 - gap * 0.5, y: secondaryY)
        addChild(upgradesBtn)

        let settingsBtn = ActionButtonNode(
            size: CGSize(width: halfWidth, height: 46),
            title: "AJUSTES",
            symbolName: "gearshape.fill",
            style: .neutral,
            action: onSettings
        )
        settingsBtn.position = CGPoint(x: halfWidth * 0.5 + gap * 0.5, y: secondaryY)
        addChild(settingsBtn)

        controls = [playButton, endlessBtn, upgradesBtn, settingsBtn]
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func updatePlayTitle(_ title: String) {
        playButton.updateTitle(title)
    }
}
