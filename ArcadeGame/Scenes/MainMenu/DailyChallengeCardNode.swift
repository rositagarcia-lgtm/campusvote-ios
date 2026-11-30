//
//  DailyChallengeCardNode.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit

final class DailyChallengeCardNode: SKNode {
    private(set) var claimControl: InteractiveControl?

    init(
        challenge: DailyChallenge,
        progress: Int,
        claimed: Bool,
        width: CGFloat,
        onClaim: @escaping () -> Void
    ) {
        super.init()

        let clampedProg = min(challenge.targetCount, progress)
        let ratio = challenge.targetCount > 0 ? CGFloat(clampedProg) / CGFloat(challenge.targetCount) : 0
        let canClaim = !claimed && clampedProg >= challenge.targetCount

        let card = SKShapeNode(rectOf: CGSize(width: width, height: 68), cornerRadius: 16)
        card.fillColor = MenuTheme.surface
        card.strokeColor = canClaim ? MenuTheme.accentEmerald.withAlphaComponent(0.85) : MenuTheme.borderSubtle
        card.lineWidth = canClaim ? 1.5 : 1
        addChild(card)

        let title = SKLabelNode(fontNamed: MenuTheme.fontDemi)
        title.text = "RETO DIARIO  •  \(clampedProg)/\(challenge.targetCount)"
        title.fontSize = 10
        title.fontColor = canClaim ? MenuTheme.accentEmerald : MenuTheme.textSecondary
        title.horizontalAlignmentMode = .left
        title.position = CGPoint(x: -width * 0.5 + 16, y: 14)
        card.addChild(title)

        let objective = SKLabelNode(fontNamed: MenuTheme.fontDemi)
        objective.text = challenge.objective
        objective.fontSize = 13
        objective.fontColor = MenuTheme.textPrimary
        objective.horizontalAlignmentMode = .left
        objective.position = CGPoint(x: -width * 0.5 + 16, y: -4)
        card.addChild(objective)

        addProgressBar(to: card, width: width, ratio: ratio, isComplete: canClaim || claimed)

        if canClaim {
            let claimBtn = ActionButtonNode(
                size: CGSize(width: 84, height: 34),
                title: "COBRAR",
                symbolName: nil,
                style: .primary(MenuTheme.accentEmerald),
                fontSize: 11,
                cornerRadius: 10,
                action: onClaim
            )
            claimBtn.position = CGPoint(x: width * 0.5 - 54, y: 0)
            card.addChild(claimBtn)
            self.claimControl = claimBtn
        } else {
            addStatusBadge(to: card, width: width, claimed: claimed, reward: challenge.reward)
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func addProgressBar(to card: SKNode, width: CGFloat, ratio: CGFloat, isComplete: Bool) {
        let barWidth = width - 122
        let track = SKShapeNode(rectOf: CGSize(width: barWidth, height: 4), cornerRadius: 2)
        track.fillColor = SKColor.white.withAlphaComponent(0.10)
        track.strokeColor = .clear
        track.position = CGPoint(x: -width * 0.5 + 16 + barWidth * 0.5, y: -20)
        card.addChild(track)

        guard ratio > 0 else { return }
        let fillW = max(6, barWidth * ratio)
        let fill = SKShapeNode(rectOf: CGSize(width: fillW, height: 4), cornerRadius: 2)
        fill.fillColor = isComplete ? MenuTheme.accentEmerald : MenuTheme.accentCyan
        fill.strokeColor = .clear
        fill.position = CGPoint(x: -barWidth * 0.5 + fillW * 0.5, y: 0)
        track.addChild(fill)
    }

    private func addStatusBadge(to card: SKNode, width: CGFloat, claimed: Bool, reward: Int) {
        let badge = SKShapeNode(rectOf: CGSize(width: 76, height: 30), cornerRadius: 10)
        badge.fillColor = SKColor.white.withAlphaComponent(0.06)
        badge.strokeColor = .clear
        badge.position = CGPoint(x: width * 0.5 - 50, y: 0)
        card.addChild(badge)

        let label = SKLabelNode(fontNamed: MenuTheme.fontBold)
        label.text = claimed ? "LISTO" : "+\(reward)"
        label.fontSize = 11
        label.fontColor = claimed ? MenuTheme.accentEmerald : MenuTheme.accentGold
        label.verticalAlignmentMode = .center
        badge.addChild(label)
    }
}
