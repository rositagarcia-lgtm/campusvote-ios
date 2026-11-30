//
//  GameViewController.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import UIKit
import SpriteKit

final class GameViewController: UIViewController {

    private var director: GameDirector?

    override func loadView() {
        self.view = SKView(frame: UIScreen.main.bounds)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard director == nil,
              let skView = view as? SKView,
              skView.bounds.size != .zero else { return }

        skView.ignoresSiblingOrder = true
        skView.preferredFramesPerSecond = 120

        skView.showsFPS = false
        skView.showsNodeCount = false
        skView.showsDrawCount = false

        let gameDirector = GameDirector(view: skView)
        self.director = gameDirector
        gameDirector.start()
    }

    override var prefersStatusBarHidden: Bool { true }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }
}
