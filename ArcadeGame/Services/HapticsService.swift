//
//  HapticsService.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import UIKit

/// Feedback táctil centralizado; respeta la preferencia de vibración de SaveManager.
final class HapticsService {
    static let shared = HapticsService()

    private let saveManager: SaveManager

    init(saveManager: SaveManager = SaveManager()) {
        self.saveManager = saveManager
    }

    func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        guard saveManager.isHapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard saveManager.isHapticsEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }

    func coinCollected() {
        impact(.light)
    }

    func playerDamaged() {
        notification(.warning)
    }

    func gameOver() {
        notification(.error)
    }
}
