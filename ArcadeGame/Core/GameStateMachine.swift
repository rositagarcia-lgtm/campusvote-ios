import GameplayKit

protocol PausableWorld: AnyObject {
    var isWorldPaused: Bool { get set }
    var physicsSpeed: CGFloat { get set }
}

protocol WorldContextProviding: AnyObject {
    var pausableWorld: PausableWorld? { get }
}

protocol ContextBoundState: AnyObject {
    var context: WorldContextProviding? { get set }
}

final class GameStateMachine: GKStateMachine {
    init() {
        super.init(states: [
            MenuState(),
            PlayingState(),
            PausedState(),
            GameOverState()
        ])
    }

    func setWorldContext(_ context: WorldContextProviding) {
        for state in [state(forClass: MenuState.self),
                      state(forClass: PlayingState.self),
                      state(forClass: PausedState.self),
                      state(forClass: GameOverState.self)] {
            (state as? ContextBoundState)?.context = context
        }
    }
}

final class MenuState: GKState, ContextBoundState {
    weak var context: WorldContextProviding?

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == PlayingState.self || stateClass == MenuState.self
    }

    override func didEnter(from previousState: GKState?) {
        context?.pausableWorld?.isWorldPaused = false
        context?.pausableWorld?.physicsSpeed = 1
    }
}

final class PlayingState: GKState, ContextBoundState {
    weak var context: WorldContextProviding?

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == PausedState.self ||
        stateClass == GameOverState.self ||
        stateClass == MenuState.self ||
        stateClass == PlayingState.self
    }

    override func didEnter(from previousState: GKState?) {
        context?.pausableWorld?.isWorldPaused = false
        context?.pausableWorld?.physicsSpeed = 1
    }
}

final class PausedState: GKState, ContextBoundState {
    weak var context: WorldContextProviding?

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == PlayingState.self || stateClass == MenuState.self
    }

    override func didEnter(from previousState: GKState?) {
        context?.pausableWorld?.isWorldPaused = true
        context?.pausableWorld?.physicsSpeed = 0
    }
}

final class GameOverState: GKState, ContextBoundState {
    weak var context: WorldContextProviding?

    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == PlayingState.self || stateClass == MenuState.self
    }

    override func didEnter(from previousState: GKState?) {
        context?.pausableWorld?.isWorldPaused = true
        context?.pausableWorld?.physicsSpeed = 0
    }
}
