import UIKit

final class SettingsView: UIView {

    // MARK: - Dependencies
    private let saveManager: SaveManager
    private let audioService: AudioService
    private let hapticsService: HapticsService
    var onClose: (() -> Void)?

    // MARK: - UI Elements
    private let blurBackdrop = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let dimView = UIView()
    private let cardView = UIView()
    private var isDismissing = false

    // MARK: - Init
    init(
        frame: CGRect,
        saveManager: SaveManager = SaveManager(),
        audioService: AudioService = AudioService(),
        hapticsService: HapticsService = .shared
    ) {
        self.saveManager = saveManager
        self.audioService = audioService
        self.hapticsService = hapticsService
        super.init(frame: frame)
        overrideUserInterfaceStyle = .dark
        setupUI()
    }

    required init?(coder: NSCoder) { return nil }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard superview != nil else { return }
        animateIn()
    }

    // MARK: - Setup
    private func setupUI() {
        backgroundColor = .clear
        setupBackdrop()
        setupCardContainer()

        let topGloss = makeTopGloss()
        let headerRow = makeHeaderRow()
        let groupContainer = makeOptionsGroup()
        let doneButton = makeDoneButton()

        let mainStack = UIStackView(arrangedSubviews: [headerRow, groupContainer, doneButton])
        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        cardView.addSubview(topGloss)
        cardView.addSubview(mainStack)

        NSLayoutConstraint.activate([
            cardView.centerXAnchor.constraint(equalTo: centerXAnchor),
            cardView.centerYAnchor.constraint(equalTo: centerYAnchor),
            cardView.widthAnchor.constraint(equalToConstant: min(332, bounds.width - 40)),

            topGloss.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 1),
            topGloss.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            topGloss.widthAnchor.constraint(equalTo: cardView.widthAnchor, constant: -48),
            topGloss.heightAnchor.constraint(equalToConstant: 1),

            mainStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 22),
            mainStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -22),
            mainStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20)
        ])
    }

    private func setupBackdrop() {
        blurBackdrop.frame = bounds
        blurBackdrop.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurBackdrop.alpha = 0
        addSubview(blurBackdrop)

        dimView.frame = bounds
        dimView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        dimView.alpha = 0
        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleClose)))
        addSubview(dimView)
    }

    private func setupCardContainer() {
        cardView.backgroundColor = UIColor(red: 0.08, green: 0.10, blue: 0.16, alpha: 0.96)
        cardView.layer.cornerRadius = 24
        cardView.layer.cornerCurve = .continuous
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = MenuTheme.borderSubtle.cgColor
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.45
        cardView.layer.shadowRadius = 28
        cardView.layer.shadowOffset = CGSize(width: 0, height: 14)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(cardView)
    }

    private func makeTopGloss() -> UIView {
        let gloss = UIView()
        gloss.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        gloss.layer.cornerRadius = 0.5
        gloss.translatesAutoresizingMaskIntoConstraints = false
        return gloss
    }

    private func makeHeaderRow() -> UIStackView {
        let titleLabel = UILabel()
        titleLabel.text = "AJUSTES"
        titleLabel.font = UIFont(name: MenuTheme.fontBold, size: 22) ?? .boldSystemFont(ofSize: 22)
        titleLabel.textColor = MenuTheme.textPrimary

        let subtitleLabel = UILabel()
        subtitleLabel.text = "AUDIO Y SENSACIONES"
        subtitleLabel.font = UIFont(name: MenuTheme.fontDemi, size: 10) ?? .systemFont(ofSize: 10, weight: .semibold)
        subtitleLabel.textColor = MenuTheme.accentCyan.withAlphaComponent(0.85)

        let titleStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        titleStack.axis = .vertical
        titleStack.spacing = 2

        let closeButton = UIButton(type: .system)
        let xConfig = UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)
        closeButton.setImage(UIImage(systemName: "xmark", withConfiguration: xConfig), for: .normal)
        closeButton.tintColor = MenuTheme.textSecondary
        closeButton.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        closeButton.layer.cornerRadius = 15
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.widthAnchor.constraint(equalToConstant: 30).isActive = true
        closeButton.heightAnchor.constraint(equalToConstant: 30).isActive = true
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)

        let headerRow = UIStackView(arrangedSubviews: [titleStack, closeButton])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        headerRow.distribution = .equalSpacing
        return headerRow
    }

    private func makeOptionsGroup() -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        container.layer.cornerRadius = 16
        container.layer.cornerCurve = .continuous
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.white.withAlphaComponent(0.07).cgColor

        let soundRow = SettingsToggleRowView(
            title: "Efectos de Sonido",
            symbol: "speaker.wave.2.fill",
            tint: MenuTheme.accentCyan,
            isOn: saveManager.areSoundEffectsEnabled
        ) { [weak self] enabled in
            self?.saveManager.areSoundEffectsEnabled = enabled
            self?.hapticsService.impact(.light)
        }

        let musicRow = SettingsToggleRowView(
            title: "Música",
            symbol: "music.note",
            tint: MenuTheme.accentMagenta,
            isOn: saveManager.isMusicEnabled
        ) { [weak self] enabled in
            self?.saveManager.isMusicEnabled = enabled
            self?.audioService.applyPreferences()
            self?.hapticsService.impact(.light)
        }

        let hapticsRow = SettingsToggleRowView(
            title: "Vibración",
            symbol: "iphone.radiowaves.left.and.right",
            tint: MenuTheme.accentGold,
            isOn: saveManager.isHapticsEnabled
        ) { [weak self] enabled in
            self?.saveManager.isHapticsEnabled = enabled
            if enabled { self?.hapticsService.impact(.medium) }
        }

        let rowsStack = UIStackView(arrangedSubviews: [
            soundRow,
            SettingsToggleRowView.makeSeparator(),
            musicRow,
            SettingsToggleRowView.makeSeparator(),
            hapticsRow
        ])
        rowsStack.axis = .vertical
        rowsStack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(rowsStack)

        NSLayoutConstraint.activate([
            rowsStack.topAnchor.constraint(equalTo: container.topAnchor),
            rowsStack.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            rowsStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            rowsStack.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        return container
    }

    private func makeDoneButton() -> UIButton {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = MenuTheme.accentEmerald
        config.baseForegroundColor = .white
        config.cornerStyle = .large
        config.attributedTitle = AttributedString(
            "LISTO",
            attributes: AttributeContainer([
                .font: UIFont(name: MenuTheme.fontBold, size: 15) ?? UIFont.boldSystemFont(ofSize: 15)
            ])
        )
        let button = UIButton(configuration: config)
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        button.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        return button
    }

    // MARK: - Animations & Actions
    private func animateIn() {
        cardView.alpha = 0
        cardView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)

        UIView.animate(
            withDuration: 0.34,
            delay: 0,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.4,
            options: [.curveEaseOut]
        ) {
            self.blurBackdrop.alpha = 1
            self.dimView.alpha = 1
            self.cardView.alpha = 1
            self.cardView.transform = .identity
        }
    }

    @objc private func handleClose() {
        guard !isDismissing else { return }
        isDismissing = true
        hapticsService.impact(.light)

        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseIn]) {
            self.blurBackdrop.alpha = 0
            self.dimView.alpha = 0
            self.cardView.alpha = 0
            self.cardView.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        } completion: { _ in
            self.removeFromSuperview()
            self.onClose?()
        }
    }
}
