import SpriteKit
import UIKit

protocol MainMenuSceneDelegate: AnyObject {
    func mainMenuSceneDidTapPlay(_ scene: MainMenuScene, selectedLevelID: String)
    func mainMenuSceneDidTapEndless(_ scene: MainMenuScene)
    func mainMenuSceneDidTapUpgrades(_ scene: MainMenuScene)
    func mainMenuSceneDidTapSettings(_ scene: MainMenuScene)
    func mainMenuSceneDidTapClaimDailyChallenge(_ scene: MainMenuScene)
}

final class MainMenuScene: SKScene {

    // MARK: - State
    weak var menuDelegate: MainMenuSceneDelegate?
    private var bestScore: Int = 0
    private var coins: Int = 0
    private var unlockedLevelID: String = Balance.initialLevelID
    private var selectedLevelID: String = Balance.initialLevelID
    private var starsByLevel: [String: Int] = [:]
    private var dailyChallenge: DailyChallenge?
    private var dailyProgress: Int = 0
    private var dailyClaimed: Bool = false

    // MARK: - Nodes & Touch Tracking
    private let backgroundNode = MenuBackgroundNode()
    private let uiLayer = SKNode()

    private var interactiveNodes: [InteractiveControl] = []
    private var activeControl: InteractiveControl?
    private var levelCards: [String: LevelCardNode] = [:]
    private var actionPanel: MenuActionPanelNode?

    // MARK: - Public API
    func configure(
        bestScore: Int,
        coins: Int,
        unlockedLevelID: String,
        selectedLevelID: String,
        starsByLevel: [String: Int],
        dailyChallenge: DailyChallenge,
        dailyProgress: Int,
        dailyClaimed: Bool
    ) {
        self.bestScore = bestScore
        self.coins = coins
        self.unlockedLevelID = unlockedLevelID
        self.selectedLevelID = selectedLevelID
        self.starsByLevel = starsByLevel
        self.dailyChallenge = dailyChallenge
        self.dailyProgress = dailyProgress
        self.dailyClaimed = dailyClaimed

        if view != nil { rebuildUI() }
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
        levelCards.removeAll()
        activeControl = nil

        let insets = view?.safeAreaInsets ?? .zero
        let contentWidth = min(size.width - 40, 340)
        let centerX = size.width * 0.5
        let topY = size.height - insets.top - 24
        let bottomY = insets.bottom + 28
        let compact = (topY - bottomY) < 620

        let statsBar = MenuStatsBarNode(width: contentWidth, bestScore: bestScore, coins: coins)
        statsBar.position = CGPoint(x: centerX, y: topY - 18)
        uiLayer.addChild(statsBar)

        let headerY = topY - (compact ? 68 : 82)
        addHeader(centerX: centerX, y: headerY)

        let challengeY = headerY - (compact ? 68 : 78)
        if let challenge = dailyChallenge {
            let card = DailyChallengeCardNode(
                challenge: challenge,
                progress: dailyProgress,
                claimed: dailyClaimed,
                width: contentWidth
            ) { [weak self] in
                guard let self else { return }
                self.menuDelegate?.mainMenuSceneDidTapClaimDailyChallenge(self)
            }
            card.position = CGPoint(x: centerX, y: challengeY)
            uiLayer.addChild(card)
            if let claimControl = card.claimControl {
                interactiveNodes.append(claimControl)
            }
        }

        let selectorY = challengeY - (compact ? 86 : 96)
        addLevelSelector(centerX: centerX, y: selectorY, totalWidth: contentWidth)
        addActionPanel(centerX: centerX, bottomY: bottomY, contentWidth: contentWidth)
    }

    private func addHeader(centerX: CGFloat, y: CGFloat) {
        let title = SKLabelNode(fontNamed: MenuTheme.fontBold)
        title.text = "NEON ARENA"
        title.fontSize = 34
        title.fontColor = MenuTheme.textPrimary
        title.position = CGPoint(x: centerX, y: y)
        uiLayer.addChild(title)

        let subtitle = SKLabelNode(fontNamed: MenuTheme.fontDemi)
        subtitle.text = "CAMPAÑA  •  ARENA TÁCTICA"
        subtitle.fontSize = 11
        subtitle.fontColor = MenuTheme.accentCyan.withAlphaComponent(0.85)
        subtitle.position = CGPoint(x: centerX, y: y - 22)
        uiLayer.addChild(subtitle)
    }

    private func addLevelSelector(centerX: CGFloat, y: CGFloat, totalWidth: CGFloat) {
        let sectionHeader = SKLabelNode(fontNamed: MenuTheme.fontDemi)
        sectionHeader.text = "SELECCIONAR SECTOR"
        sectionHeader.fontSize = 11
        sectionHeader.fontColor = MenuTheme.textSecondary
        sectionHeader.horizontalAlignmentMode = .left
        sectionHeader.position = CGPoint(x: centerX - totalWidth * 0.5 + 4, y: y + 46)
        uiLayer.addChild(sectionHeader)

        let levels = visibleLevelNumbers()
        let maxUnlockedNum = Balance.levelNumber(from: unlockedLevelID)
        let spacing: CGFloat = 10
        let cardWidth = (totalWidth - spacing * CGFloat(levels.count - 1)) / CGFloat(levels.count)
        let startX = centerX - totalWidth * 0.5 + cardWidth * 0.5

        for (index, num) in levels.enumerated() {
            let levelID = Balance.levelID(for: num)
            let unlocked = num <= maxUnlockedNum
            let card = LevelCardNode(
                size: CGSize(width: cardWidth, height: 74),
                levelNumber: num,
                stars: starsByLevel[levelID] ?? 0,
                isUnlocked: unlocked,
                isSelected: levelID == selectedLevelID
            ) { [weak self] in
                guard let self, unlocked else { return }
                self.selectLevel(levelID)
            }
            card.position = CGPoint(x: startX + CGFloat(index) * (cardWidth + spacing), y: y)
            uiLayer.addChild(card)
            levelCards[levelID] = card
            if unlocked { interactiveNodes.append(card) }
        }
    }

    private func addActionPanel(centerX: CGFloat, bottomY: CGFloat, contentWidth: CGFloat) {
        let panel = MenuActionPanelNode(
            contentWidth: contentWidth,
            playTitle: "JUGAR \(Balance.displayName(for: selectedLevelID))",
            onPlay: { [weak self] in
                guard let self else { return }
                self.menuDelegate?.mainMenuSceneDidTapPlay(self, selectedLevelID: self.selectedLevelID)
            },
            onEndless: { [weak self] in
                guard let self else { return }
                self.menuDelegate?.mainMenuSceneDidTapEndless(self)
            },
            onUpgrades: { [weak self] in
                guard let self else { return }
                self.menuDelegate?.mainMenuSceneDidTapUpgrades(self)
            },
            onSettings: { [weak self] in
                guard let self else { return }
                self.menuDelegate?.mainMenuSceneDidTapSettings(self)
            }
        )
        panel.position = CGPoint(x: centerX, y: bottomY)
        uiLayer.addChild(panel)
        interactiveNodes.append(contentsOf: panel.controls)
        actionPanel = panel
    }

    private func selectLevel(_ levelID: String) {
        guard selectedLevelID != levelID else { return }
        selectedLevelID = levelID
        HapticsService.shared.impact(.light)
        for (id, card) in levelCards {
            card.setSelected(id == levelID, animated: true)
        }
        actionPanel?.updatePlayTitle("JUGAR \(Balance.displayName(for: levelID))")
    }

    private func visibleLevelNumbers() -> [Int] {
        let maxUnlocked = max(3, Balance.levelNumber(from: unlockedLevelID))
        return [maxUnlocked - 2, maxUnlocked - 1, maxUnlocked]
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
        if isInside {
            HapticsService.shared.impact(.medium)
            control.triggerAction()
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        activeControl?.setHighlighted(false)
        activeControl = nil
    }
}
