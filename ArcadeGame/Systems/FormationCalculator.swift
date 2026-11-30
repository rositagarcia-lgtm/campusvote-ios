import CoreGraphics

enum FormationCalculator {

    static func points(for pattern: WavePattern, in arenaSize: CGSize) -> [CGPoint] {
        let width = max(320, arenaSize.width)
        let height = max(568, arenaSize.height)
        let centerX = width * 0.5
        let safeTop = height - 110
        let safeMarginX: CGFloat = 38

        func clampX(_ x: CGFloat) -> CGFloat {
            min(max(x, safeMarginX), width - safeMarginX)
        }

        switch pattern {
        case .vFormation(let count):
            let total = max(1, count)
            let apexY = max(height * 0.62, safeTop - 75)
            var result: [CGPoint] = [CGPoint(x: centerX, y: apexY)]
            var wingStep = 1

            while result.count < total {
                let offsetX = CGFloat(wingStep) * 42
                let offsetY = CGFloat(wingStep) * 28
                let y = min(safeTop, apexY + offsetY)

                result.append(CGPoint(x: clampX(centerX - offsetX), y: y))
                if result.count < total {
                    result.append(CGPoint(x: clampX(centerX + offsetX), y: y))
                }
                wingStep += 1
            }
            return result

        case .circleFormation(let count):
            let total = max(1, count)
            let centerY = max(height * 0.68, safeTop - 95)
            let radius = min(width * 0.28, 95)
            return (0..<total).map { index in
                let angle = (CGFloat(index) / CGFloat(total)) * (.pi * 2)
                let x = clampX(centerX + cos(angle) * radius)
                let y = min(safeTop, centerY + sin(angle) * radius * 0.75)
                return CGPoint(x: x, y: y)
            }

        case .zigzag(let count):
            let total = max(1, count)
            let leftX = width * 0.28
            let rightX = width * 0.72
            return (0..<total).map { index in
                let x = index.isMultiple(of: 2) ? leftX : rightX
                let y = max(height * 0.56, safeTop - CGFloat(index) * 34)
                return CGPoint(x: clampX(x), y: y)
            }

        case .boss:
            return [CGPoint(x: centerX, y: safeTop - 25)]
        }
    }
}
