import SpriteKit

final class SpecialCatchableNode: CatchableNode {
    enum Kind {
        case heart
        case angryWasp
    }

    let kind: Kind
    private let art = SKNode()

    init(kind: Kind) {
        self.kind = kind
        switch kind {
        case .heart:
            super.init(
                outcome: .heal(1),
                category: .heart,
                movementSpeed: GameplayTuning.heartMovementSpeed,
                feedbackColor: SKColor(red: 0.96, green: 0.27, blue: 0.41, alpha: 1)
            )
            name = "heartPickup"
        case .angryWasp:
            super.init(
                outcome: .damage(2),
                category: .hazard,
                movementSpeed: GameplayTuning.hazardMovementSpeed,
                feedbackColor: SKColor(red: 0.95, green: 0.18, blue: 0.13, alpha: 1)
            )
            name = "hazard"
        }

        let hitArea = SKShapeNode(ellipseOf: CGSize(width: 66, height: 58))
        hitArea.fillColor = SKColor.white.withAlphaComponent(0.001)
        hitArea.strokeColor = .clear
        addChild(hitArea)
        addChild(art)

        switch kind {
        case .heart: buildHeart()
        case .angryWasp: buildAngryWasp()
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildHeart() {
        let glow = SKShapeNode(circleOfRadius: 22)
        glow.fillColor = SKColor(red: 1, green: 0.44, blue: 0.55, alpha: 0.14)
        glow.strokeColor = SKColor.white.withAlphaComponent(0.45)
        glow.lineWidth = 2
        glow.glowWidth = 5
        art.addChild(glow)

        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: -17))
        path.addCurve(
            to: CGPoint(x: -20, y: 6),
            control1: CGPoint(x: -8, y: -9),
            control2: CGPoint(x: -22, y: -1)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: 17),
            control1: CGPoint(x: -20, y: 17),
            control2: CGPoint(x: -7, y: 20)
        )
        path.addCurve(
            to: CGPoint(x: 20, y: 6),
            control1: CGPoint(x: 7, y: 20),
            control2: CGPoint(x: 20, y: 17)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: -17),
            control1: CGPoint(x: 22, y: -1),
            control2: CGPoint(x: 8, y: -9)
        )
        path.closeSubpath()

        let heart = SKShapeNode(path: path)
        heart.fillColor = SKColor(red: 0.95, green: 0.27, blue: 0.42, alpha: 1)
        heart.strokeColor = SKColor(red: 0.67, green: 0.12, blue: 0.25, alpha: 1)
        heart.lineWidth = 2
        art.addChild(heart)

        let highlight = SKShapeNode(ellipseOf: CGSize(width: 7, height: 4))
        highlight.fillColor = SKColor.white.withAlphaComponent(0.70)
        highlight.strokeColor = .clear
        highlight.position = CGPoint(x: -8, y: 8)
        highlight.zRotation = -0.4
        art.addChild(highlight)

        let pulse = SKAction.sequence([
            .scale(to: 1.08, duration: 0.48),
            .scale(to: 0.96, duration: 0.48)
        ])
        pulse.timingMode = .easeInEaseOut
        art.run(.repeatForever(pulse))
    }

    private func buildAngryWasp() {
        let aura = SKShapeNode(circleOfRadius: 25)
        aura.fillColor = SKColor(red: 1, green: 0.12, blue: 0.08, alpha: 0.10)
        aura.strokeColor = SKColor(red: 0.90, green: 0.10, blue: 0.08, alpha: 0.45)
        aura.lineWidth = 2
        aura.glowWidth = 4
        art.addChild(aura)

        for side: CGFloat in [-1, 1] {
            let wing = SKShapeNode(ellipseOf: CGSize(width: 25, height: 11))
            wing.fillColor = SKColor.white.withAlphaComponent(0.64)
            wing.strokeColor = SKColor(red: 0.40, green: 0.12, blue: 0.10, alpha: 0.40)
            wing.lineWidth = 1
            wing.position = CGPoint(x: side * 14, y: 10)
            wing.zRotation = side * -0.42
            art.addChild(wing)
            let flap = SKAction.sequence([
                .rotate(byAngle: side * 0.20, duration: 0.07),
                .rotate(byAngle: side * -0.20, duration: 0.07)
            ])
            wing.run(.repeatForever(flap))
        }

        let body = SKShapeNode(ellipseOf: CGSize(width: 28, height: 33))
        body.fillColor = SKColor(red: 0.91, green: 0.18, blue: 0.14, alpha: 1)
        body.strokeColor = SKColor(red: 0.34, green: 0.07, blue: 0.08, alpha: 1)
        body.lineWidth = 2
        art.addChild(body)

        for y: CGFloat in [-8, 1, 10] {
            let stripe = SKShapeNode(rectOf: CGSize(width: 25, height: 5), cornerRadius: 1.5)
            stripe.fillColor = SKColor(red: 0.12, green: 0.09, blue: 0.09, alpha: 1)
            stripe.strokeColor = .clear
            stripe.position.y = y
            art.addChild(stripe)
        }

        let stingerPath = CGMutablePath()
        stingerPath.move(to: CGPoint(x: 0, y: -23))
        stingerPath.addLine(to: CGPoint(x: -5, y: -13))
        stingerPath.addLine(to: CGPoint(x: 5, y: -13))
        stingerPath.closeSubpath()
        let stinger = SKShapeNode(path: stingerPath)
        stinger.fillColor = SKColor(red: 0.15, green: 0.08, blue: 0.08, alpha: 1)
        stinger.strokeColor = .clear
        art.addChild(stinger)

        for side: CGFloat in [-1, 1] {
            let eye = SKShapeNode(circleOfRadius: 5)
            eye.fillColor = .white
            eye.strokeColor = .clear
            eye.position = CGPoint(x: side * 7, y: 12)
            art.addChild(eye)

            let pupil = SKShapeNode(circleOfRadius: 2.6)
            pupil.fillColor = SKColor(red: 0.20, green: 0.04, blue: 0.04, alpha: 1)
            pupil.strokeColor = .clear
            pupil.position = CGPoint(x: side * -1.2, y: -0.7)
            eye.addChild(pupil)

            let browPath = CGMutablePath()
            browPath.move(to: CGPoint(x: side * 2, y: 19))
            browPath.addLine(to: CGPoint(x: side * 12, y: 16))
            let brow = SKShapeNode(path: browPath)
            brow.strokeColor = SKColor(red: 0.24, green: 0.03, blue: 0.04, alpha: 1)
            brow.lineWidth = 2.5
            brow.lineCap = .round
            art.addChild(brow)
        }

        let warning = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        warning.text = "!"
        warning.fontSize = 13
        warning.fontColor = SKColor(red: 0.95, green: 0.86, blue: 0.26, alpha: 1)
        warning.verticalAlignmentMode = .center
        warning.position = CGPoint(x: 22, y: 23)
        art.addChild(warning)

        let menace = SKAction.sequence([
            .rotate(toAngle: 0.05, duration: 0.12),
            .rotate(toAngle: -0.05, duration: 0.12)
        ])
        art.run(.repeatForever(menace))
    }
}
