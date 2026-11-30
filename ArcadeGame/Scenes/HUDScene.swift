import SpriteKit
import UIKit

final class HUDNode: SKNode {

    // MARK: - Design System (Unificado)
    private enum Theme {
        static let surface = SKColor(red: 0.09, green: 0.12, blue: 0.19, alpha: 0.88)
        static let surfaceElevated = SKColor(red: 0.08, green: 0.10, blue: 0.16, alpha: 0.96)
        static let borderSubtle = SKColor.white.withAlphaComponent(0.12)

        static let accentCyan = SKColor(red: 0.18, green: 0.85, blue: 1.0, alpha: 1.0)
        static let accentGold = SKColor(red: 1.0, green: 0.80, blue: 0.22, alpha: 1.0)
        static let accentCrimson = SKColor(red: 0.96, green: 0.28, blue: 0.44, alpha: 1.0)

        static let textPrimary = SKColor.white
        static let textSecondary = SKColor.white.withAlphaComponent(0.62)
        static let textMuted = SKColor.white.withAlphaComponent(0.30)

        static let fontBold = "AvenirNext-Bold"
        static let fontDemi = "AvenirNext-DemiBold"
        static let fontMedium = "AvenirNext-Medium"
    }

    static let pauseButtonName = "hud_pause_button"

    private let scoreLabel = SKLabelNode(fontNamed: Theme.fontBold)
    private let comboPill = SKShapeNode(rectOf: CGSize(width: 96, height: 22), cornerRadius: 11)
    private let comboLabel = SKLabelNode(fontNamed: Theme.fontBold)
    private let waveLabel = SKLabelNode(fontNamed: Theme.fontDemi)
    private let pauseButton = SKShapeNode(rectOf: CGSize(width: 42, height: 42), cornerRadius: 13)
    private let pauseOverlay = SKNode()

    private var healthSegments: [SKShapeNode] = []
    private var lastScore: Int = 0
    private var lastCombo: Int = 1

    // MARK: - Setup
    func setup(in sceneSize: CGSize, safeTopInset: CGFloat = 54, maxHealth: Int) {
        removeAllChildren()
        healthSegments.removeAll()
        lastScore = 0
        lastCombo = 1

        let topY = sceneSize.height - safeTopInset - 18
        let leftX: CGFloat = 18

        // 1. Segmentos de vida (tope estricto de 3)
        let cappedMaxHealth = min(Balance.playerHardCapHealth, max(1, maxHealth))
        let segmentWidth: CGFloat = 22
        let spacing: CGFloat = 5
        let segmentsTotalWidth = CGFloat(cappedMaxHealth) * segmentWidth + CGFloat(cappedMaxHealth - 1) * spacing
        let segmentsCenterX = leftX + segmentsTotalWidth * 0.5

        for index in 0..<cappedMaxHealth {
            let segment = SKShapeNode(rectOf: CGSize(width: segmentWidth, height: 11), cornerRadius: 4)
            segment.fillColor = Theme.accentCyan
            segment.strokeColor = SKColor.white.withAlphaComponent(0.28)
            segment.lineWidth = 1
            segment.glowWidth = 2.0
            segment.position = CGPoint(
                x: leftX + segmentWidth * 0.5 + CGFloat(index) * (segmentWidth + spacing),
                y: topY
            )
            addChild(segment)
            healthSegments.append(segment)
        }

        // 2. Cápsula de Combo debajo de las vidas
        comboPill.fillColor = Theme.surface
        comboPill.strokeColor = Theme.borderSubtle
        comboPill.lineWidth = 1
        comboPill.position = CGPoint(x: segmentsCenterX, y: topY - 25)
        addChild(comboPill)

        comboLabel.fontSize = 11
        comboLabel.fontColor = Theme.textSecondary
        comboLabel.verticalAlignmentMode = .center
        comboLabel.text = "COMBO x1"
        comboPill.addChild(comboLabel)

        // 3. Puntaje y progreso de oleada al centro
        scoreLabel.fontSize = 26
        scoreLabel.fontColor = Theme.textPrimary
        scoreLabel.verticalAlignmentMode = .center
        scoreLabel.position = CGPoint(x: sceneSize.width * 0.5, y: topY)
        scoreLabel.text = "0"
        addChild(scoreLabel)

        waveLabel.fontSize = 11
        waveLabel.fontColor = Theme.accentCyan.withAlphaComponent(0.90)
        waveLabel.verticalAlignmentMode = .center
        waveLabel.position = CGPoint(x: sceneSize.width * 0.5, y: topY - 23)
        waveLabel.text = "NIVEL 1  •  0/7 DRONES"
        addChild(waveLabel)

        // 4. Botón de Pausa con SF Symbol
        pauseButton.name = HUDNode.pauseButtonName
        pauseButton.fillColor = Theme.surface
        pauseButton.strokeColor = Theme.borderSubtle
        pauseButton.lineWidth = 1
        pauseButton.position = CGPoint(x: sceneSize.width - 18 - 21, y: topY)
        addChild(pauseButton)

        let gloss = SKShapeNode(rectOf: CGSize(width: 26, height: 1), cornerRadius: 0.5)
        gloss.fillColor = SKColor.white.withAlphaComponent(0.20)
        gloss.strokeColor = .clear
        gloss.position = CGPoint(x: 0, y: 19.5)
        gloss.name = HUDNode.pauseButtonName
        pauseButton.addChild(gloss)

        if let tex = symbolTexture(name: "pause.fill", pointSize: 14, weight: .bold, color: Theme.textPrimary) {
            let icon = SKSpriteNode(texture: tex)
            icon.name = HUDNode.pauseButtonName
            pauseButton.addChild(icon)
        }

        setupPauseOverlay(sceneSize: sceneSize)
    }

    private func setupPauseOverlay(sceneSize: CGSize) {
        pauseOverlay.removeAllChildren()
        pauseOverlay.isHidden = true
        pauseOverlay.zPosition = 50

        let dim = SKShapeNode(rectOf: sceneSize)
        dim.fillColor = SKColor.black.withAlphaComponent(0.65)
        dim.strokeColor = .clear
        dim.position = CGPoint(x: sceneSize.width * 0.5, y: sceneSize.height * 0.5)
        pauseOverlay.addChild(dim)

        let cardWidth = min(300, sceneSize.width - 48)
        let cardHeight: CGFloat = 168
        let card = SKShapeNode(rectOf: CGSize(width: cardWidth, height: cardHeight), cornerRadius: 20)
        card.fillColor = Theme.surfaceElevated
        card.strokeColor = Theme.borderSubtle
        card.lineWidth = 1.2
        card.position = CGPoint(x: sceneSize.width * 0.5, y: sceneSize.height * 0.5)
        pauseOverlay.addChild(card)

        if let tex = symbolTexture(name: "pause.circle.fill", pointSize: 28, weight: .semibold, color: Theme.accentCyan) {
            let icon = SKSpriteNode(texture: tex)
            icon.position = CGPoint(x: 0, y: 44)
            card.addChild(icon)
        }

        let title = SKLabelNode(fontNamed: Theme.fontBold)
        title.text = "JUEGO EN PAUSA"
        title.fontSize = 20
        title.fontColor = Theme.textPrimary
        title.verticalAlignmentMode = .center
        title.position = CGPoint(x: 0, y: 6)
        card.addChild(title)

        let hint = SKLabelNode(fontNamed: Theme.fontMedium)
        hint.text = "Toca en cualquier parte para reanudar"
        hint.fontSize = 13
        hint.fontColor = Theme.textSecondary
        hint.verticalAlignmentMode = .center
        hint.position = CGPoint(x: 0, y: -24)
        card.addChild(hint)

        addChild(pauseOverlay)
    }

    // MARK: - Updates
    func updateScore(_ score: Int) {
        scoreLabel.text = "\(score)"
        if score > lastScore {
            scoreLabel.removeAction(forKey: "scorePulse")
            scoreLabel.run(.sequence([
                .scale(to: 1.12, duration: 0.07),
                .scale(to: 1.0, duration: 0.10)
            ]), withKey: "scorePulse")
        }
        lastScore = score
    }

    func updateCombo(_ multiplier: Int) {
        let clamped = max(1, multiplier)
        comboLabel.text = "COMBO x\(clamped)"

        if clamped >= 5 {
            comboLabel.fontColor = Theme.accentGold
            comboPill.strokeColor = Theme.accentGold.withAlphaComponent(0.65)
            comboPill.fillColor = Theme.accentGold.withAlphaComponent(0.14)
        } else if clamped >= 2 {
            comboLabel.fontColor = Theme.accentCyan
            comboPill.strokeColor = Theme.accentCyan.withAlphaComponent(0.55)
            comboPill.fillColor = Theme.accentCyan.withAlphaComponent(0.12)
        } else {
            comboLabel.fontColor = Theme.textSecondary
            comboPill.strokeColor = Theme.borderSubtle
            comboPill.fillColor = Theme.surface
        }

        if clamped > lastCombo {
            comboPill.removeAction(forKey: "comboPop")
            comboPill.run(.sequence([
                .scale(to: 1.14, duration: 0.08),
                .scale(to: 1.0, duration: 0.10)
            ]), withKey: "comboPop")
        }
        lastCombo = clamped
    }

    func updateWaveProgress(levelNumber: Int, destroyed: Int, total: Int) {
        waveLabel.text = "NIVEL \(levelNumber)  •  \(destroyed)/\(max(1, total)) DRONES"
    }

    func updateHealth(_ current: Int) {
        let clampedCurrent = min(healthSegments.count, max(0, current))
        let isCritical = clampedCurrent <= Balance.dangerHealthThreshold

        for (index, segment) in healthSegments.enumerated() {
            if index < clampedCurrent {
                segment.fillColor = isCritical ? Theme.accentCrimson : Theme.accentCyan
                segment.strokeColor = SKColor.white.withAlphaComponent(0.32)
                segment.alpha = 1.0
            } else {
                segment.fillColor = Theme.textMuted
                segment.strokeColor = SKColor.white.withAlphaComponent(0.08)
                segment.alpha = 0.45
            }
        }
    }

    func setPausedOverlayVisible(_ visible: Bool) {
        guard pauseOverlay.isHidden == visible else { return }
        pauseOverlay.isHidden = !visible
        if visible {
            pauseOverlay.alpha = 0
            pauseOverlay.run(.fadeIn(withDuration: 0.16))
        }
    }

    // MARK: - SF Symbol Helper
    private func symbolTexture(name: String, pointSize: CGFloat, weight: UIImage.SymbolWeight, color: UIColor) -> SKTexture? {
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
        guard let image = UIImage(systemName: name, withConfiguration: config)?
            .withTintColor(color, renderingMode: .alwaysOriginal) else { return nil }
        let renderer = UIGraphicsImageRenderer(size: image.size)
        let rendered = renderer.image { _ in image.draw(at: .zero) }
        return SKTexture(image: rendered)
    }
}
