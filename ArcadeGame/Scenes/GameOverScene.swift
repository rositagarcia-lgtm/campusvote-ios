import SpriteKit

protocol GameOverSceneDelegate: AnyObject {
    func gameOverSceneDidTapNextLevel(_ scene: GameOverScene)
    func gameOverSceneDidTapUpgrades(_ scene: GameOverScene)
    func gameOverSceneDidTapRestart(_ scene: GameOverScene)
    func gameOverSceneDidTapMenu(_ scene: GameOverScene)
}

final class GameOverScene: SKScene {

    weak var gameOverDelegate: GameOverSceneDelegate?

    private var score: Int = 0
    private var bestScore: Int = 0
    private var coins: Int = 0
    private var didWin: Bool = false
    private var nextLevelTitle: String = ""
    private var isNewRecord: Bool = false
    private var levelResult: LevelResult?
    private var actionsNode: GameOverActionsNode?

    func configure(
        score: Int,
        bestScore: Int,
        coins: Int,
        didWin: Bool,
        nextLevelTitle: String,
        isNewRecord: Bool,
        result: LevelResult?
    ) {
        self.score = score
        self.bestScore = bestScore
        self.coins = coins
        self.didWin = didWin
        self.nextLevelTitle = nextLevelTitle
        self.isNewRecord = isNewRecord
        self.levelResult = result
    }

    override func didMove(to view: SKView) {
        backgroundColor = GameOverTheme.background
        setupUI()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        if view != nil { setupUI() }
    }

    private func setupUI() {
        removeAllChildren()
        actionsNode = nil

        let centerX = size.width * 0.5
        let safeTop = view?.safeAreaInsets.top ?? 44
        let safeBottom = view?.safeAreaInsets.bottom ?? 34
        let usableHeight = size.height - safeTop - safeBottom
        let contentWidth = min(332, size.width - 40)
        let accentColor = didWin ? GameOverTheme.accentEmerald : GameOverTheme.accentCrimson

        addChild(GameOverComponents.makeBackgroundAtmosphere(
            size: size,
            accent: accentColor,
            topY: size.height - safeTop - 70
        ))

        let rootNode = SKNode()
        addChild(rootNode)
        var cursorY: CGFloat = 0

        let badge = GameOverComponents.makeStatusPill(
            text: didWin ? "MISIÓN CUMPLIDA" : "FIN DE PARTIDA",
            color: accentColor
        )
        badge.position = CGPoint(x: centerX, y: cursorY)
        rootNode.addChild(badge)
        cursorY -= 38

        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = didWin ? "¡NIVEL COMPLETADO!" : "NAVE DESTRUIDA"
        titleLabel.fontSize = 26
        titleLabel.fontColor = GameOverTheme.textPrimary
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: centerX, y: cursorY)
        rootNode.addChild(titleLabel)
        cursorY -= 44

        let starsRow = GameOverComponents.makeStarsRow(earned: levelResult?.stars ?? 0)
        starsRow.position = CGPoint(x: centerX, y: cursorY)
        rootNode.addChild(starsRow)
        cursorY -= 66

        let statsHeight: CGFloat = 78
        let statsCard = GameOverComponents.makeStatsCard(
            width: contentWidth,
            height: statsHeight,
            score: score,
            bestScore: bestScore,
            coins: coins,
            isNewRecord: isNewRecord
        )
        statsCard.position = CGPoint(x: centerX, y: cursorY)
        rootNode.addChild(statsCard)
        cursorY -= (statsHeight * 0.5 + 14)

        if let missions = levelResult?.missions, !missions.isEmpty {
            let visible = Array(missions.prefix(3))
            let missionsHeight = CGFloat(visible.count) * 26 + 38
            let missionsCard = GameOverComponents.makeMissionsCard(
                missions: visible,
                didWin: didWin,
                width: contentWidth,
                height: missionsHeight
            )
            missionsCard.position = CGPoint(x: centerX, y: cursorY - missionsHeight * 0.5)
            rootNode.addChild(missionsCard)
            cursorY -= (missionsHeight + 20)
        } else {
            cursorY -= 8
        }

        let actions = GameOverActionsNode()
        let actionsHeight = actions.configure(
            didWin: didWin,
            nextLevelTitle: nextLevelTitle,
            contentWidth: contentWidth
        )
        actions.position = CGPoint(x: centerX, y: cursorY)
        actions.onAction = { [weak self] action in self?.handleAction(action) }
        rootNode.addChild(actions)
        actionsNode = actions
        cursorY -= actionsHeight

        let totalBlockHeight = abs(cursorY) + 14
        let centerY = safeBottom + usableHeight * 0.5
        rootNode.position = CGPoint(x: 0, y: centerY + totalBlockHeight * 0.5 - 14)

        rootNode.alpha = 0
        rootNode.run(.fadeIn(withDuration: 0.25))
    }

    private func handleAction(_ action: GameOverActionID) {
        switch action {
        case .next: gameOverDelegate?.gameOverSceneDidTapNextLevel(self)
        case .upgrades: gameOverDelegate?.gameOverSceneDidTapUpgrades(self)
        case .restart: gameOverDelegate?.gameOverSceneDidTapRestart(self)
        case .menu: gameOverDelegate?.gameOverSceneDidTapMenu(self)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let actionsNode else { return }
        actionsNode.handleTouchBegan(at: touch.location(in: actionsNode))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let actionsNode else { return }
        actionsNode.handleTouchEnded(at: touch.location(in: actionsNode))
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        actionsNode?.handleTouchCancelled()
    }
}
