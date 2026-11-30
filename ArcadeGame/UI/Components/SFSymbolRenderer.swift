//
//  SFSymbolRenderer.swift
//  MyApp
//
//  Created by Alumno Tecsup on 30/11/26.
//

import SpriteKit
import UIKit

enum SFSymbolRenderer {
    static func texture(
        name: String,
        pointSize: CGFloat,
        weight: UIImage.SymbolWeight = .semibold,
        color: UIColor
    ) -> SKTexture? {
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
        guard let image = UIImage(systemName: name, withConfiguration: config)?
            .withTintColor(color, renderingMode: .alwaysOriginal) else { return nil }
        let renderer = UIGraphicsImageRenderer(size: image.size)
        let rendered = renderer.image { _ in image.draw(at: .zero) }
        return SKTexture(image: rendered)
    }
}
