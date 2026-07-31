import SpriteKit

final class BugNode: SKNode {
    enum Kind: CaseIterable {
        case fly
        case dragonfly
        case goldenFirefly

        var points: Int {
            switch self {
            case .fly: 1
            case .dragonfly: 2
            case .goldenFirefly: 5
            }
        }

        var speed: CGFloat {
            switch self {
            case .fly: 90
            case .dragonfly: 150
            case .goldenFirefly: 118
            }
        }

        var particleColor: SKColor {
            switch self {
            case .fly: SKColor(red: 0.32, green: 0.36, blue: 0.39, alpha: 1)
            case .dragonfly: SKColor(red: 0.20, green: 0.72, blue: 0.76, alpha: 1)
            case .goldenFirefly: SKColor(red: 1.0, green: 0.77, blue: 0.20, alpha: 1)
            }
        }
    }

    let kind: Kind
    var isCaught = false

    private let art = SKNode()

    init(kind: Kind) {
        self.kind = kind
        super.init()

        name = "bug"
        zPosition = 30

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

    func playCaughtAnimation() {
        removeAction(forKey: "travel")

        let pop = SKAction.group([
            .scale(to: 1.45, duration: 0.12),
            .fadeOut(withDuration: 0.12),
            .rotate(byAngle: 0.35, duration: 0.12)
        ])
        pop.timingMode = .easeOut
        run(pop)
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
