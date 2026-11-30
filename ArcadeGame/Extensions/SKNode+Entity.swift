//
//  SKNode+Entity.swift.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import GameplayKit

private var entityAssociationKey: UInt8 = 0

extension SKNode {
    var entity: GKEntity? {
        get {
            return objc_getAssociatedObject(self, &entityAssociationKey) as? GKEntity
        }
        set {
            objc_setAssociatedObject(self, &entityAssociationKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}
