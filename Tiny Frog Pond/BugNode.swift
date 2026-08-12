import SpriteKit

final class BugNode: CatchableNode {
    enum Kind: CaseIterable {
        case fly
        case dragonfly
        case goldenFirefly
        case ladybug
        case jewelBeetle

        var points: Int {
            switch self {
            case .fly: 1
            case .dragonfly: 2
            case .goldenFirefly: 5
            case .ladybug: 3
            case .jewelBeetle: 4
            }
        }

        var speed: CGFloat {
            switch self {
            case .fly: 90
            case .dragonfly: 150
            case .goldenFirefly: 118
            case .ladybug: 112
            case .jewelBeetle: 140
            }
        }

        var particleColor: SKColor {
            switch self {
            case .fly: SKColor(red: 0.32, green: 0.36, blue: 0.39, alpha: 1)
            case .dragonfly: SKColor(red: 0.20, green: 0.72, blue: 0.76, alpha: 1)
            case .goldenFirefly: SKColor(red: 1.0, green: 0.77, blue: 0.20, alpha: 1)
            case .ladybug: SKColor(red: 0.91, green: 0.20, blue: 0.20, alpha: 1)
            case .jewelBeetle: SKColor(red: 0.10, green: 0.76, blue: 0.69, alpha: 1)
            }
        }
    }

    let kind: Kind

    private let art = SKNode()

    init(kind: Kind) {
        self.kind = kind
        super.init(
            outcome: .points(kind.points),
            category: .normalBug,
            movementSpeed: kind.speed,
            feedbackColor: kind.particleColor
        )

        name = "bug"

        let hitArea = SKShapeNode(ellipseOf: CGSize(width: 62, height: 52))
        hitArea.fillColor = SKColor.white.withAlphaComponent(0.001)
        hitArea.strokeColor = .clear
        addChild(hitArea)
        addChild(art)

        switch kind {
        case .fly:
            buildFly()
        case .dragonfly:
            buildDragonfly()
        case .goldenFirefly:
            buildGoldenFirefly()
        case .ladybug:
            buildLadybug()
        case .jewelBeetle:
            buildJewelBeetle()
        }

        let bob = SKAction.sequence([
            .moveBy(x: 0, y: 3, duration: 0.28),
            .moveBy(x: 0, y: -3, duration: 0.28)
        ])
        bob.timingMode = .easeInEaseOut
        art.run(.repeatForever(bob))
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildFly() {
        let leftWing = wing(size: CGSize(width: 21, height: 12))
        leftWing.position = CGPoint(x: -11, y: 7)
        leftWing.zRotation = 0.35
        art.addChild(leftWing)

        let rightWing = wing(size: CGSize(width: 21, height: 12))
        rightWing.position = CGPoint(x: 11, y: 7)
        rightWing.zRotation = -0.35
        art.addChild(rightWing)

        let body = SKShapeNode(ellipseOf: CGSize(width: 17, height: 25))
        body.fillColor = SKColor(red: 0.19, green: 0.24, blue: 0.25, alpha: 1)
        body.strokeColor = .clear
        art.addChild(body)

        let stripe = SKShapeNode(rectOf: CGSize(width: 16, height: 4), cornerRadius: 2)
        stripe.fillColor = SKColor(red: 0.42, green: 0.48, blue: 0.47, alpha: 1)
        stripe.strokeColor = .clear
        art.addChild(stripe)

        addEyes(to: art, spacing: 5, y: 9, size: 5)
        flap(leftWing, direction: 1)
        flap(rightWing, direction: -1)
    }

    private func buildDragonfly() {
        for (x, y, angle) in [
            (-15.0, 8.0, 0.30),
            (15.0, 8.0, -0.30),
            (-14.0, -5.0, -0.20),
            (14.0, -5.0, 0.20)
        ] {
            let dragonflyWing = wing(size: CGSize(width: 28, height: 9))
            dragonflyWing.position = CGPoint(x: x, y: y)
            dragonflyWing.zRotation = angle
            dragonflyWing.fillColor = SKColor(red: 0.82, green: 0.98, blue: 0.98, alpha: 0.72)
            art.addChild(dragonflyWing)
            flap(dragonflyWing, direction: x < 0 ? 1 : -1)
        }

        let body = SKShapeNode(rectOf: CGSize(width: 9, height: 39), cornerRadius: 4.5)
        body.fillColor = SKColor(red: 0.13, green: 0.58, blue: 0.64, alpha: 1)
        body.strokeColor = .clear
        art.addChild(body)

        let head = SKShapeNode(circleOfRadius: 7)
        head.fillColor = SKColor(red: 0.15, green: 0.68, blue: 0.70, alpha: 1)
        head.strokeColor = .clear
        head.position.y = 21
        art.addChild(head)
        addEyes(to: art, spacing: 5, y: 23, size: 4)
    }

    private func buildGoldenFirefly() {
        let glow = SKShapeNode(circleOfRadius: 15)
        glow.fillColor = SKColor(red: 1.0, green: 0.78, blue: 0.20, alpha: 0.25)
        glow.strokeColor = SKColor(red: 1.0, green: 0.83, blue: 0.28, alpha: 0.65)
        glow.lineWidth = 2
        glow.glowWidth = 8
        art.addChild(glow)

        let leftWing = wing(size: CGSize(width: 22, height: 11))
        leftWing.position = CGPoint(x: -12, y: 7)
        leftWing.zRotation = 0.4
        art.addChild(leftWing)

        let rightWing = wing(size: CGSize(width: 22, height: 11))
        rightWing.position = CGPoint(x: 12, y: 7)
        rightWing.zRotation = -0.4
        art.addChild(rightWing)

        let body = SKShapeNode(ellipseOf: CGSize(width: 18, height: 27))
        body.fillColor = SKColor(red: 0.98, green: 0.67, blue: 0.12, alpha: 1)
        body.strokeColor = SKColor(red: 0.64, green: 0.38, blue: 0.07, alpha: 1)
        body.lineWidth = 2
        art.addChild(body)
        addEyes(to: art, spacing: 5, y: 9, size: 4.5)

        flap(leftWing, direction: 1)
        flap(rightWing, direction: -1)

        let pulse = SKAction.sequence([
            .fadeAlpha(to: 0.72, duration: 0.48),
            .fadeAlpha(to: 1, duration: 0.48)
        ])
        glow.run(.repeatForever(pulse))
    }

    private func buildLadybug() {
        let leftWing = wing(size: CGSize(width: 20, height: 10))
        leftWing.position = CGPoint(x: -12, y: 5)
        leftWing.zRotation = 0.45
        art.addChild(leftWing)

        let rightWing = wing(size: CGSize(width: 20, height: 10))
        rightWing.position = CGPoint(x: 12, y: 5)
        rightWing.zRotation = -0.45
        art.addChild(rightWing)

        let shell = SKShapeNode(ellipseOf: CGSize(width: 27, height: 31))
        shell.fillColor = SKColor(red: 0.91, green: 0.20, blue: 0.20, alpha: 1)
        shell.strokeColor = SKColor(red: 0.39, green: 0.09, blue: 0.10, alpha: 1)
        shell.lineWidth = 2
        art.addChild(shell)

        let seam = SKShapeNode(rectOf: CGSize(width: 2, height: 26), cornerRadius: 1)
        seam.fillColor = SKColor(red: 0.30, green: 0.08, blue: 0.09, alpha: 1)
        seam.strokeColor = .clear
        seam.position.y = -1
        art.addChild(seam)

        for point in [
            CGPoint(x: -7, y: 5), CGPoint(x: 7, y: 5),
            CGPoint(x: -7, y: -7), CGPoint(x: 7, y: -7)
        ] {
            let spot = SKShapeNode(circleOfRadius: 2.7)
            spot.fillColor = SKColor(red: 0.18, green: 0.08, blue: 0.08, alpha: 1)
            spot.strokeColor = .clear
            spot.position = point
            art.addChild(spot)
        }

        let head = SKShapeNode(ellipseOf: CGSize(width: 19, height: 11))
        head.fillColor = SKColor(red: 0.18, green: 0.10, blue: 0.09, alpha: 1)
        head.strokeColor = .clear
        head.position.y = 14
        art.addChild(head)
        addEyes(to: art, spacing: 4, y: 17, size: 3.5)
        flap(leftWing, direction: 1)
        flap(rightWing, direction: -1)
    }

    private func buildJewelBeetle() {
        let shine = SKShapeNode(ellipseOf: CGSize(width: 36, height: 39))
        shine.fillColor = SKColor(red: 0.15, green: 0.86, blue: 0.77, alpha: 0.20)
        shine.strokeColor = .clear
        shine.glowWidth = 6
        art.addChild(shine)

        let shell = SKShapeNode(ellipseOf: CGSize(width: 24, height: 34))
        shell.fillColor = SKColor(red: 0.08, green: 0.65, blue: 0.61, alpha: 1)
        shell.strokeColor = SKColor(red: 0.04, green: 0.29, blue: 0.37, alpha: 1)
        shell.lineWidth = 2
        art.addChild(shell)

        let highlight = SKShapeNode(ellipseOf: CGSize(width: 6, height: 20))
        highlight.fillColor = SKColor.white.withAlphaComponent(0.40)
        highlight.strokeColor = .clear
        highlight.position = CGPoint(x: -5, y: 2)
        highlight.zRotation = -0.12
        art.addChild(highlight)

        for side: CGFloat in [-1, 1] {
            for y: CGFloat in [-8, 0, 8] {
                let legPath = CGMutablePath()
                legPath.move(to: CGPoint(x: side * 8, y: y))
                legPath.addLine(to: CGPoint(x: side * 18, y: y - 3))
                let leg = SKShapeNode(path: legPath)
                leg.strokeColor = SKColor(red: 0.04, green: 0.27, blue: 0.32, alpha: 1)
                leg.lineWidth = 2
                leg.lineCap = .round
                art.addChild(leg)
            }
        }

        addEyes(to: art, spacing: 4.5, y: 13, size: 3.8)
        let shimmer = SKAction.sequence([
            .fadeAlpha(to: 0.42, duration: 0.65),
            .fadeAlpha(to: 0.12, duration: 0.65)
        ])
        shine.run(.repeatForever(shimmer))
    }

    private func wing(size: CGSize) -> SKShapeNode {
        let wing = SKShapeNode(ellipseOf: size)
        wing.fillColor = SKColor.white.withAlphaComponent(0.68)
        wing.strokeColor = SKColor.white.withAlphaComponent(0.45)
        wing.lineWidth = 1
        return wing
    }

    private func flap(_ wing: SKNode, direction: CGFloat) {
        let flap = SKAction.sequence([
            .rotate(byAngle: 0.18 * direction, duration: 0.09),
            .rotate(byAngle: -0.18 * direction, duration: 0.09)
        ])
        wing.run(.repeatForever(flap))
    }

    private func addEyes(
        to parent: SKNode,
        spacing: CGFloat,
        y: CGFloat,
        size: CGFloat
    ) {
        for x in [-spacing, spacing] {
            let eye = SKShapeNode(circleOfRadius: size)
            eye.fillColor = .white
            eye.strokeColor = .clear
            eye.position = CGPoint(x: x, y: y)
            parent.addChild(eye)

            let pupil = SKShapeNode(circleOfRadius: size * 0.48)
            pupil.fillColor = SKColor(red: 0.08, green: 0.12, blue: 0.12, alpha: 1)
            pupil.strokeColor = .clear
            pupil.position.y = 0.4
            eye.addChild(pupil)
        }
    }
}
