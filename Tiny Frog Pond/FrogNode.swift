import SpriteKit

final class FrogNode: SKNode {
    let palette: FrogPalette
    private let bodyRoot = SKNode()
    private let eyesRoot = SKNode()
    private let smile = SKShapeNode()
    private let openMouth = SKShapeNode(ellipseOf: CGSize(width: 25, height: 15))

    init(palette: FrogPalette = .classic) {
        self.palette = palette
        super.init()
        zPosition = 40
        buildLilyPad()
        buildFrog()
        startIdleAnimations()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func mouthPoint(in node: SKNode) -> CGPoint {
        bodyRoot.convert(CGPoint(x: 0, y: 35), to: node)
    }

    func lean(toward point: CGPoint) {
        guard let parent else { return }
        let localPoint = parent.convert(point, to: self)
        let angle = max(-0.12, min(0.12, (localPoint.x / 250) * -0.12))

        let lean = SKAction.group([
            .rotate(toAngle: angle, duration: 0.08, shortestUnitArc: true),
            .scaleX(to: 1.04, duration: 0.08)
        ])
        lean.timingMode = .easeOut
        bodyRoot.run(lean, withKey: "lean")
        animateMouthOpen()
    }

    func relax() {
        let relax = SKAction.group([
            .rotate(toAngle: 0, duration: 0.12, shortestUnitArc: true),
            .scaleX(to: 1, duration: 0.12)
        ])
        relax.timingMode = .easeInEaseOut
        bodyRoot.run(relax, withKey: "lean")
        animateMouthClosed()
    }

    func reactToMiss() {
        let shake = SKAction.sequence([
            .moveBy(x: -5, y: 0, duration: 0.04),
            .moveBy(x: 10, y: 0, duration: 0.08),
            .moveBy(x: -5, y: 0, duration: 0.04)
        ])
        bodyRoot.run(shake, withKey: "miss")
    }

    private func buildLilyPad() {
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 164, height: 46))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.10)
        shadow.strokeColor = .clear
        shadow.position.y = -6
        addChild(shadow)

        let pad = SKShapeNode(ellipseOf: CGSize(width: 158, height: 48))
        pad.fillColor = SKColor(red: 0.16, green: 0.56, blue: 0.32, alpha: 1)
        pad.strokeColor = SKColor(red: 0.11, green: 0.43, blue: 0.25, alpha: 1)
        pad.lineWidth = 2
        pad.name = "lilyPad"
        addChild(pad)

        let float = SKAction.sequence([
            .rotate(toAngle: 0.012, duration: 1.5),
            .rotate(toAngle: -0.012, duration: 1.5)
        ])
        float.timingMode = .easeInEaseOut
        pad.run(.repeatForever(float))
    }

    private func buildFrog() {
        bodyRoot.position.y = 10
        bodyRoot.zPosition = 3
        addChild(bodyRoot)

        let green = palette.base.spriteColor
        let lightGreen = palette.light.spriteColor
        let darkGreen = palette.dark.spriteColor
        let faceColor = FrogPalette.classic.dark.spriteColor

        for x in [-43.0, 43.0] {
            let leg = SKShapeNode(ellipseOf: CGSize(width: 48, height: 25))
            leg.fillColor = green
            leg.strokeColor = darkGreen.withAlphaComponent(0.25)
            leg.lineWidth = 2
            leg.position = CGPoint(x: x, y: 10)
            bodyRoot.addChild(leg)
        }

        let body = SKShapeNode(ellipseOf: CGSize(width: 105, height: 76))
        body.fillColor = green
        body.strokeColor = darkGreen.withAlphaComponent(0.35)
        body.lineWidth = 2
        body.position.y = 31
        bodyRoot.addChild(body)

        let belly = SKShapeNode(ellipseOf: CGSize(width: 66, height: 49))
        belly.fillColor = lightGreen
        belly.strokeColor = .clear
        belly.position.y = 24
        bodyRoot.addChild(belly)

        eyesRoot.position.y = 62
        eyesRoot.zPosition = 4
        bodyRoot.addChild(eyesRoot)

        for x in [-27.0, 27.0] {
            let eye = SKShapeNode(circleOfRadius: 17)
            eye.fillColor = .white
            eye.strokeColor = faceColor.withAlphaComponent(0.35)
            eye.lineWidth = 2
            eye.position.x = x
            eyesRoot.addChild(eye)

            let pupil = SKShapeNode(circleOfRadius: 8)
            pupil.fillColor = faceColor
            pupil.strokeColor = .clear
            pupil.position.y = 1
            eye.addChild(pupil)

            let highlight = SKShapeNode(circleOfRadius: 2.6)
            highlight.fillColor = .white
            highlight.strokeColor = .clear
            highlight.position = CGPoint(x: 2.6, y: 3.2)
            pupil.addChild(highlight)
        }

        for x in [-37.0, 37.0] {
            let cheek = SKShapeNode(ellipseOf: CGSize(width: 17, height: 10))
            cheek.fillColor = SKColor(red: 0.98, green: 0.55, blue: 0.60, alpha: 0.52)
            cheek.strokeColor = .clear
            cheek.position = CGPoint(x: x, y: 34)
            bodyRoot.addChild(cheek)
        }

        let smilePath = CGMutablePath()
        smilePath.move(to: CGPoint(x: -12, y: 35))
        smilePath.addQuadCurve(
            to: CGPoint(x: 12, y: 35),
            control: CGPoint(x: 0, y: 27)
        )
        smile.path = smilePath
        smile.strokeColor = faceColor
        smile.lineWidth = 2.5
        smile.lineCap = .round
        smile.zPosition = 5
        bodyRoot.addChild(smile)

        openMouth.fillColor = faceColor
        openMouth.strokeColor = .clear
        openMouth.position.y = 34
        openMouth.zPosition = 5
        openMouth.alpha = 0
        openMouth.xScale = 0.45
        openMouth.yScale = 0.15
        bodyRoot.addChild(openMouth)

        let tongueTip = SKShapeNode(
            ellipseOf: CGSize(width: 13, height: 6)
        )
        tongueTip.fillColor = SKColor(
            red: 0.98,
            green: 0.43,
            blue: 0.57,
            alpha: 1
        )
        tongueTip.strokeColor = .clear
        tongueTip.position.y = -2
        openMouth.addChild(tongueTip)
    }

    private func animateMouthOpen() {
        smile.removeAllActions()
        openMouth.removeAllActions()

        let hideSmile = SKAction.group([
            .fadeOut(withDuration: 0.05),
            .scaleX(to: 0.4, duration: 0.05),
            .scaleY(to: 0.35, duration: 0.05)
        ])
        hideSmile.timingMode = .easeIn
        smile.run(hideSmile)

        let revealMouth = SKAction.group([
            .fadeIn(withDuration: 0.08),
            .scaleX(to: 1, duration: 0.08),
            .scaleY(to: 1, duration: 0.08)
        ])
        revealMouth.timingMode = .easeOut
        openMouth.run(revealMouth)
    }

    private func animateMouthClosed() {
        smile.removeAllActions()
        openMouth.removeAllActions()

        let hideMouth = SKAction.group([
            .fadeOut(withDuration: 0.07),
            .scaleX(to: 0.45, duration: 0.07),
            .scaleY(to: 0.15, duration: 0.07)
        ])
        hideMouth.timingMode = .easeIn
        openMouth.run(hideMouth)

        let restoreSmile = SKAction.group([
            .fadeIn(withDuration: 0.10),
            .scaleX(to: 1, duration: 0.10),
            .scaleY(to: 1, duration: 0.10)
        ])
        restoreSmile.timingMode = .easeOut
        smile.run(restoreSmile)
    }

    private func startIdleAnimations() {
        let breathe = SKAction.sequence([
            .moveBy(x: 0, y: 2.5, duration: 0.9),
            .moveBy(x: 0, y: -2.5, duration: 0.9)
        ])
        breathe.timingMode = .easeInEaseOut
        bodyRoot.run(.repeatForever(breathe), withKey: "breathe")

        let blink = SKAction.sequence([
            .wait(forDuration: 2.4, withRange: 2.2),
            .scaleY(to: 0.12, duration: 0.07),
            .scaleY(to: 1, duration: 0.09)
        ])
        eyesRoot.run(.repeatForever(blink), withKey: "blink")
    }
}
