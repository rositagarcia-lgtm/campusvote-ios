import SpriteKit
import GameplayKit
import UIKit

final class SpriteComponent: GKComponent {
    private static var cachedTextures: [String: SKTexture] = [:]

    let node: SKSpriteNode

    var position: CGPoint {
        get { node.position }
        set { node.position = newValue }
    }

    init(textureNamed textureName: String, size: CGSize, position: CGPoint = .zero) {
        let texture = SpriteComponent.resolveTexture(named: textureName, size: size)
        let node = SKSpriteNode(texture: texture, size: size)
        node.position = position
        self.node = node
        super.init()
    }

    required init?(coder aDecoder: NSCoder) {
        return nil
    }

    private static func resolveTexture(named name: String, size: CGSize) -> SKTexture {
        let key = "\(name)_\(Int(size.width))x\(Int(size.height))"
        if let existing = cachedTextures[key] {
            return existing
        }

        if UIImage(named: name) != nil {
            let texture = SKTexture(imageNamed: name)
            cachedTextures[key] = texture
            return texture
        }

        let rendered: SKTexture
        switch name {
        case Balance.playerTextureName:
            rendered = makePlayerTexture(size: size)
        case Balance.enemyTextureName:
            rendered = makeEnemyTexture(size: size)
        case Balance.coinTextureName:
            rendered = makeCoinTexture(size: size)
        case Balance.projectileTextureName:
            rendered = makeProjectileTexture(size: size)
        case Balance.powerUpWeaponTextureName:
            rendered = makePowerUpTexture(size: size, fillColor: UIColor(red: 0.15, green: 0.88, blue: 1.0, alpha: 1.0), symbol: "W")
        case Balance.powerUpShieldTextureName:
            rendered = makePowerUpTexture(size: size, fillColor: UIColor(red: 0.22, green: 0.88, blue: 0.45, alpha: 1.0), symbol: "+")
        default:
            rendered = makeFallbackTexture(size: size)
        }

        cachedTextures[key] = rendered
        return rendered
    }

    private static func makePlayerTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let w = size.width
            let h = size.height

            let path = UIBezierPath()
            path.move(to: CGPoint(x: w * 0.5, y: 2))
            path.addLine(to: CGPoint(x: w - 2, y: h - 4))
            path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.76))
            path.addLine(to: CGPoint(x: 2, y: h - 4))
            path.close()

            cg.setShadow(offset: .zero, blur: 6, color: UIColor.cyan.cgColor)
            UIColor(red: 0.15, green: 0.88, blue: 1.0, alpha: 1.0).setFill()
            path.fill()

            UIColor.white.setStroke()
            path.lineWidth = 2
            path.stroke()

            let core = UIBezierPath(
                ovalIn: CGRect(x: w * 0.36, y: h * 0.42, width: w * 0.28, height: w * 0.28)
            )
            UIColor.white.setFill()
            core.fill()
        }
        return SKTexture(image: image)
    }

    private static func makeEnemyTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let w = size.width
            let h = size.height

            let path = UIBezierPath()
            path.move(to: CGPoint(x: w * 0.5, y: 2))
            path.addLine(to: CGPoint(x: w - 2, y: h * 0.5))
            path.addLine(to: CGPoint(x: w * 0.5, y: h - 2))
            path.addLine(to: CGPoint(x: 2, y: h * 0.5))
            path.close()

            cg.setShadow(offset: .zero, blur: 6, color: UIColor.systemPink.cgColor)
            UIColor(red: 0.96, green: 0.20, blue: 0.48, alpha: 1.0).setFill()
            path.fill()

            UIColor(red: 1.0, green: 0.75, blue: 0.85, alpha: 1.0).setStroke()
            path.lineWidth = 2
            path.stroke()

            let eye = UIBezierPath(
                ovalIn: CGRect(x: w * 0.38, y: h * 0.38, width: w * 0.24, height: h * 0.24)
            )
            UIColor(red: 0.12, green: 0.04, blue: 0.10, alpha: 1.0).setFill()
            eye.fill()
        }
        return SKTexture(image: image)
    }

    private static func makeCoinTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)

            cg.setShadow(offset: .zero, blur: 5, color: UIColor.systemYellow.cgColor)
            UIColor(red: 1.0, green: 0.82, blue: 0.18, alpha: 1.0).setFill()
            UIBezierPath(ovalIn: rect).fill()

            UIColor.white.setStroke()
            let ring = UIBezierPath(ovalIn: rect.insetBy(dx: 3, dy: 3))
            ring.lineWidth = 1.5
            ring.stroke()
        }
        return SKTexture(image: image)
    }

    private static func makeProjectileTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1)

            cg.setShadow(offset: .zero, blur: 4, color: UIColor.cyan.cgColor)
            UIColor(red: 0.20, green: 0.95, blue: 1.0, alpha: 1.0).setFill()
            UIBezierPath(roundedRect: rect, cornerRadius: size.width * 0.5).fill()

            let core = rect.insetBy(dx: 1.2, dy: 3)
            UIColor.white.setFill()
            UIBezierPath(roundedRect: core, cornerRadius: core.width * 0.5).fill()
        }
        return SKTexture(image: image)
    }

    private static func makePowerUpTexture(size: CGSize, fillColor: UIColor, symbol: String) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)

            cg.setShadow(offset: .zero, blur: 6, color: fillColor.cgColor)
            fillColor.setFill()
            UIBezierPath(roundedRect: rect, cornerRadius: 7).fill()

            UIColor.white.setStroke()
            let border = UIBezierPath(roundedRect: rect, cornerRadius: 7)
            border.lineWidth = 2
            border.stroke()

            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 13),
                .foregroundColor: UIColor.white
            ]
            let textSize = (symbol as NSString).size(withAttributes: attrs)
            let point = CGPoint(
                x: (size.width - textSize.width) * 0.5,
                y: (size.height - textSize.height) * 0.5
            )
            (symbol as NSString).draw(at: point, withAttributes: attrs)
        }
        return SKTexture(image: image)
    }

    private static func makeFallbackTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { _ in
            UIColor.systemTeal.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 6).fill()
        }
        return SKTexture(image: image)
    }
}
