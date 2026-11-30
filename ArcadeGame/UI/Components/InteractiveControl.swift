//
//  InteractiveControl.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import UIKit

protocol InteractiveControl: AnyObject {
    func hitTest(touch: UITouch, in scene: SKScene) -> Bool
    func setHighlighted(_ highlighted: Bool)
    func triggerAction()
}
