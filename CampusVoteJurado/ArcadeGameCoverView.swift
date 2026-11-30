import SwiftUI
import SpriteKit

struct ArcadeGameCoverView: UIViewRepresentable {
    var onDismiss: (() -> Void)? = nil

    final class HostingSKView: SKView {
        var onLayoutBounds: ((SKView) -> Void)?

        override func layoutSubviews() {
            super.layoutSubviews()
            onLayoutBounds?(self)
        }
    }

    func makeUIView(context: Context) -> HostingSKView {
        let skView = HostingSKView(frame: .zero)
        skView.ignoresSiblingOrder = true
        skView.backgroundColor = .black
        skView.preferredFramesPerSecond = 120
        skView.onLayoutBounds = { view in
            context.coordinator.startIfNeeded(in: view)
        }
        return skView
    }

    func updateUIView(_ uiView: HostingSKView, context: Context) {
        context.coordinator.onDismiss = onDismiss
        context.coordinator.startIfNeeded(in: uiView)
    }

    static func dismantleUIView(_ uiView: HostingSKView, coordinator: Coordinator) {
        uiView.onLayoutBounds = nil
        coordinator.director = nil
        uiView.presentScene(nil)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onDismiss: onDismiss)
    }

    final class Coordinator {
        var director: GameDirector?
        var onDismiss: (() -> Void)?

        init(onDismiss: (() -> Void)?) {
            self.onDismiss = onDismiss
        }

        func startIfNeeded(in skView: SKView) {
            guard director == nil,
                  skView.bounds.size.width > 0,
                  skView.bounds.size.height > 0 else {
                return
            }
            let gameDirector = GameDirector(view: skView)
            self.director = gameDirector
            gameDirector.start()
        }

        func closeGame() {
            onDismiss?()
        }
    }
}
