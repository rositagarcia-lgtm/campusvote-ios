import SpriteKit
import UIKit

protocol UpgradesSceneDelegate: AnyObject {
    func upgradesScene(_ scene: UpgradesScene, didPurchaseUpgrade upgrade: UpgradeType) -> Bool
    func upgradesSceneDidTapBack(_ scene: UpgradesScene)
}

final class UpgradesScene: SKScene {

    // MARK: - State
    weak var upgradesDelegate: UpgradesSceneDelegate?
    private var coins: Int = 0
    private var upgrades = PlayerUpgrades()

    // MARK: - Layers & Controls
    private let backgroundNode = MenuBackgroundNode()
    private let uiLayer = SKNode()
    private var interactiveNodes: [InteractiveControl] = []
    private var activeControl: InteractiveControl?

    // MARK: - Public API
    func configure(coins: Int, upgrades: PlayerUpgrades) {
        self.coins = coins
        self.upgrades = upgrades
        if view != nil { rebuildUI() }
    }

    func refresh(coins: Int, upgrades: PlayerUpgrades) {
        configure(coins: coins, upgrades: upgrades)
    }

    // MARK: - Lifecycle
    override func didMove(to view: SKView) {
        backgroundColor = MenuTheme.background
        if backgroundNode.parent == nil { addChild(backgroundNode) }
        if uiLayer.parent == nil { addChild(uiLayer) }

        backgroundNode.configure(for: size)
        rebuildUI()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        guard view != nil else { return }
        backgroundNode.configure(for: size)
        rebuildUI()
    }

    // MARK: - UI Layout
    private func rebuildUI() {
        uiLayer.removeAllChildren()
        interactiveNodes.removeAll()
        activeControl = nil

        let insets = view?.safeAreaInsets ?? .zero
        let contentWidth = min(size.width - 40, 340)
        let centerX = size.width * 0.5
        let topY = size.height - insets.top - 24
        let bottomY = insets.bottom + 28
        let headerY = topY - 22

        addHeader(centerX: centerX, y: headerY, contentWidth: contentWidth)
        addUpgradeCards(centerX: centerX, startY: headerY - 88, contentWidth: contentWidth)

        let backBtn = ActionButtonNode(
            size: CGSize(width: contentWidth, height: 50),
            title: "VOLVER AL MENÚ",
            symbolName: "chevron.left",
            style: .neutral
        ) { [weak self] in
            guard let self else { return }
            HapticsService.shared.impact(.light)
            self.upgradesDelegate?.upgradesSceneDidTapBack(self)
        }
        backBtn.position = CGPoint(x: centerX, y: bottomY + 26)
        uiLayer.addChild(backBtn)
        interactiveNodes.append(backBtn)
    }

    private func addHeader(centerX: CGFloat, y: CGFloat, contentWidth: CGFloat) {
        let leftX = centerX - contentWidth * 0.5

        let titleLabel = SKLabelNode(fontNamed: MenuTheme.fontBold)
        titleLabel.text = "HANGAR"
        titleLabel.fontSize = 24
        titleLabel.fontColor = MenuTheme.textPrimary
        titleLabel.horizontalAlignmentMode = .left
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: leftX, y: y)
        uiLayer.addChild(titleLabel)

        let subtitleLabel = SKLabelNode(fontNamed: MenuTheme.fontDemi)
        subtitleLabel.text = "MEJORAS PERMANENTES"
        subtitleLabel.fontSize = 10
        subtitleLabel.fontColor = MenuTheme.accentCyan.withAlphaComponent(0.85)
        subtitleLabel.horizontalAlignmentMode = .left
        subtitleLabel.position = CGPoint(x: leftX, y: y - 22)
        uiLayer.addChild(subtitleLabel)

        let walletPill = buildWalletPill()
        walletPill.position = CGPoint(x: centerX + contentWidth * 0.5 - 58, y: y - 4)
        uiLayer.addChild(walletPill)
    }

    private func addUpgradeCards(centerX: CGFloat, startY: CGFloat, contentWidth: CGFloat) {
        let cardHeight: CGFloat = 82
        let spacing: CGFloat = 12
        var currentY = startY

        for upgrade in UpgradeType.allCases {
            let maxed = upgrades.isMaxed(upgrade)
            let card = UpgradeCardNode(
                size: CGSize(width: contentWidth, height: cardHeight),
                title: upgrade.title,
                description: description(for: upgrade),
                statusText: upgrades.levelLabel(for: upgrade),
                symbolName: symbolName(for: upgrade),
                cost: upgrade.cost,
                isMaxed: maxed,
                canAfford: !maxed && coins >= upgrade.cost
            )
            card.onTap = { [weak self, weak card] in
                guard let self else { return }
                let purchased = self.upgradesDelegate?.upgradesScene(self, didPurchaseUpgrade: upgrade) ?? false
                if purchased {
                    HapticsService.shared.impact(.medium)
                } else {
                    HapticsService.shared.impact(.light)
                    card?.playDeniedShake()
                }
            }
            card.position = CGPoint(x: centerX, y: currentY)
            uiLayer.addChild(card)
            interactiveNodes.append(card)
            currentY -= (cardHeight + spacing)
        }
    }

    private func buildWalletPill() -> SKNode {
        let pill = SKShapeNode(rectOf: CGSize(width: 116, height: 34), cornerRadius: 17)
        pill.fillColor = MenuTheme.surface
        pill.strokeColor = MenuTheme.accentGold.withAlphaComponent(0.45)
        pill.lineWidth = 1.2

        if let tex = SFSymbolRenderer.texture(name: "circle.hexagongrid.fill", pointSize: 13, weight: .bold, color: MenuTheme.accentGold) {
            let icon = SKSpriteNode(texture: tex)
            icon.position = CGPoint(x: -36, y: 0)
            pill.addChild(icon)
        }

        let coinsLabel = SKLabelNode(fontNamed: MenuTheme.fontBold)
        coinsLabel.text = "\(coins)"
        coinsLabel.fontSize = 14
        coinsLabel.fontColor = MenuTheme.accentGold
        coinsLabel.verticalAlignmentMode = .center
        coinsLabel.horizontalAlignmentMode = .left
        coinsLabel.position = CGPoint(x: -20, y: 0)
        pill.addChild(coinsLabel)

        return pill
    }

    private func description(for upgrade: UpgradeType) -> String {
        switch upgrade {
        case .speedBoost:          return "+10% de agilidad en tu nave"
        case .maxHealth:           return "+1 segmento extra de escudo"
        case .permanentDoubleShot: return "Doble láser desde el inicio"
        case .regenerativeShield:  return "Regenera +1 HP cada 10s"
        }
    }

    private func symbolName(for upgrade: UpgradeType) -> String {
        switch upgrade {
        case .speedBoost:          return "bolt.fill"
        case .maxHealth:           return "shield.fill"
        case .permanentDoubleShot: return "scope"
        case .regenerativeShield:  return "waveform.path.ecg"
        }
    }

    // MARK: - Touch Handling
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        for control in interactiveNodes where control.hitTest(touch: touch, in: self) {
            activeControl = control
            control.setHighlighted(true)
            return
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let control = activeControl else { return }
        control.setHighlighted(control.hitTest(touch: touch, in: self))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let control = activeControl else { return }
        let isInside = control.hitTest(touch: touch, in: self)
        control.setHighlighted(false)
        activeControl = nil
        if isInside { control.triggerAction() }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        activeControl?.setHighlighted(false)
        activeControl = nil
    }
}
