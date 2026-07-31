import SpriteKit

#if canImport(UIKit)
import UIKit
#endif

final class GameScene: SKScene {
    private enum Phase {
        case running
        case paused
        case gameOver
    }

    private enum Name {
        static let pause = "pauseButton"
        static let resume = "resumeButton"
        static let restart = "restartButton"
        static let menu = "menuButton"
    }

    static let roundDuration: TimeInterval = 75
    private static let catchSound = SKAction.playSoundFileNamed(
        "slurp.wav",
        waitForCompletion: false
    )

    var onGameOver: ((Int) -> Void)?
    var onReturnToMenu: (() -> Void)?
    var soundEnabled = true

    private let backgroundLayer = SKNode()
    private let worldLayer = SKNode()
    private let interfaceLayer = SKNode()

    private var frog = FrogNode()
    private var scoreLabel = SKLabelNode()
    private var timerLabel = SKLabelNode()
    private var livesLabel = SKLabelNode()
    private var overlay: SKNode?

    private var phase: Phase = .running
    private var score = 0
    private var lives = 3
    private var timeRemaining = GameScene.roundDuration
    private var spawnAccumulator: TimeInterval = 0
    private var lastUpdateTime: TimeInterval = 0
    private var catchInProgress = false
    private var hasBuiltScene = false

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.58, green: 0.83, blue: 0.83, alpha: 1)
        rebuildScene()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        guard view != nil, oldSize != size else { return }
        rebuildScene()
    }

    override func update(_ currentTime: TimeInterval) {
        guard phase == .running else {
            lastUpdateTime = currentTime
            return
        }

        guard lastUpdateTime > 0 else {
            lastUpdateTime = currentTime
            return
        }

        let deltaTime = min(currentTime - lastUpdateTime, 0.1)
        lastUpdateTime = currentTime

        timeRemaining = max(0, timeRemaining - deltaTime)
        updateTimerLabel()

        if timeRemaining <= 0 {
            finishGame(reason: "Time’s up!")
            return
        }

        spawnAccumulator += deltaTime
        let progress = 1 - (timeRemaining / Self.roundDuration)
        let spawnInterval = 1.28 - (0.52 * progress)

        if spawnAccumulator >= spawnInterval {
            spawnAccumulator = 0
            spawnBug(progress: progress)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        if containsNamedNode(Name.pause, in: touchedNodes), phase == .running {
            showPause()
            return
        }

        if phase == .paused {
            if containsNamedNode(Name.resume, in: touchedNodes) {
                hidePause()
            } else if containsNamedNode(Name.menu, in: touchedNodes) {
                onReturnToMenu?()
            }
            return
        }

        if phase == .gameOver {
            if containsNamedNode(Name.restart, in: touchedNodes) {
                startNewGame()
            } else if containsNamedNode(Name.menu, in: touchedNodes) {
                onReturnToMenu?()
            }
            return
        }

        if !catchInProgress,
           let bug = touchedNodes.lazy.compactMap({ self.bugAncestor(from: $0) }).first,
           !bug.isCaught {
            catchBug(bug)
        } else {
            createRipple(at: location)
        }
    }

    func pauseForInterruption() {
        if phase == .running {
            showPause()
        }
    }

    func endSession() {
        removeAllActions()
        worldLayer.removeAllActions()
        worldLayer.children.forEach { $0.removeAllActions() }
    }

    private func rebuildScene() {
        removeAllChildren()

        backgroundLayer.removeAllChildren()
        worldLayer.removeAllChildren()
        interfaceLayer.removeAllChildren()

        backgroundLayer.zPosition = 0
        worldLayer.zPosition = 10
        interfaceLayer.zPosition = 100

        addChild(backgroundLayer)
        addChild(worldLayer)
        addChild(interfaceLayer)

        buildBackground()
        buildInterface()
        hasBuiltScene = true
        startNewGame()
    }

    private func startNewGame() {
        guard hasBuiltScene else { return }

        overlay?.removeFromParent()
        overlay = nil
        worldLayer.removeAllActions()
        worldLayer.removeAllChildren()
        worldLayer.isPaused = false

        frog = FrogNode()
        frog.position = CGPoint(x: size.width / 2, y: max(102, size.height * 0.125))
        worldLayer.addChild(frog)

        score = 0
        lives = 3
        timeRemaining = Self.roundDuration
        spawnAccumulator = 0.72
        lastUpdateTime = 0
        catchInProgress = false
        phase = .running

        updateScoreLabel()
        updateLivesLabel(animated: false)
        updateTimerLabel()
    }

    private func buildBackground() {
        let pond = SKShapeNode(rectOf: size)
        pond.position = CGPoint(x: size.width / 2, y: size.height / 2)
        pond.fillColor = SKColor(red: 0.58, green: 0.83, blue: 0.83, alpha: 1)
        pond.strokeColor = .clear
        backgroundLayer.addChild(pond)

        let topGlow = SKShapeNode(ellipseOf: CGSize(width: size.width * 1.45, height: 260))
        topGlow.fillColor = SKColor(red: 0.77, green: 0.94, blue: 0.90, alpha: 0.46)
        topGlow.strokeColor = .clear
        topGlow.position = CGPoint(x: size.width / 2, y: size.height - 50)
        backgroundLayer.addChild(topGlow)

        for index in 0..<6 {
            let y = size.height * (0.22 + CGFloat(index) * 0.115)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -20, y: y))
            path.addCurve(
                to: CGPoint(x: size.width + 20, y: y + 3),
                control1: CGPoint(x: size.width * 0.27, y: y + 12),
                control2: CGPoint(x: size.width * 0.72, y: y - 10)
            )

            let waterLine = SKShapeNode(path: path)
            waterLine.strokeColor = SKColor.white.withAlphaComponent(index.isMultiple(of: 2) ? 0.17 : 0.10)
            waterLine.lineWidth = 2
            waterLine.lineCap = .round
            backgroundLayer.addChild(waterLine)
        }

        addReeds(onLeft: true)
        addReeds(onLeft: false)
        addDecorativeLilyPad(
            at: CGPoint(x: 38, y: size.height * 0.34),
            scale: 0.48,
            rotation: 0.16
        )
        addDecorativeLilyPad(
            at: CGPoint(x: size.width - 36, y: size.height * 0.61),
            scale: 0.36,
            rotation: -0.22
        )

        for index in 0..<8 {
            let bubble = SKShapeNode(circleOfRadius: CGFloat(3 + index % 3))
            bubble.fillColor = SKColor.white.withAlphaComponent(0.16)
            bubble.strokeColor = SKColor.white.withAlphaComponent(0.24)
            bubble.lineWidth = 1
            bubble.position = CGPoint(
                x: size.width * CGFloat(8 + (index * 29) % 85) / 100,
                y: size.height * CGFloat(20 + (index * 17) % 70) / 100
            )
            backgroundLayer.addChild(bubble)
        }
    }

    private func addReeds(onLeft: Bool) {
        let reeds = SKNode()
        reeds.position.x = onLeft ? 5 : size.width - 5
        reeds.position.y = 8
        backgroundLayer.addChild(reeds)

        for index in 0..<5 {
            let direction: CGFloat = onLeft ? 1 : -1
            let height = CGFloat(115 + index * 19)
            let startX = direction * CGFloat(index * 8)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: startX, y: 0))
            path.addCurve(
                to: CGPoint(
                    x: startX + direction * CGFloat(10 + index * 2),
                    y: height
                ),
                control1: CGPoint(x: startX, y: height * 0.4),
                control2: CGPoint(x: startX + direction * 15, y: height * 0.75)
            )

            let stem = SKShapeNode(path: path)
            stem.strokeColor = SKColor(red: 0.16, green: 0.48, blue: 0.28, alpha: 0.72)
            stem.lineWidth = CGFloat(5 + index % 2)
            stem.lineCap = .round
            reeds.addChild(stem)

            let leaf = SKShapeNode(ellipseOf: CGSize(width: 24, height: 9))
            leaf.fillColor = SKColor(red: 0.22, green: 0.56, blue: 0.32, alpha: 0.70)
            leaf.strokeColor = .clear
            leaf.position = CGPoint(
                x: startX + direction * CGFloat(8 + index * 2),
                y: height * 0.68
            )
            leaf.zRotation = direction * 0.4
            reeds.addChild(leaf)
        }

        let sway = SKAction.sequence([
            .rotate(toAngle: onLeft ? 0.018 : -0.018, duration: 1.8),
            .rotate(toAngle: onLeft ? -0.018 : 0.018, duration: 1.8)
        ])
        sway.timingMode = .easeInEaseOut
        reeds.run(.repeatForever(sway))
    }

    private func addDecorativeLilyPad(
        at position: CGPoint,
        scale: CGFloat,
        rotation: CGFloat
    ) {
        let pad = SKShapeNode(ellipseOf: CGSize(width: 120, height: 43))
        pad.fillColor = SKColor(red: 0.20, green: 0.57, blue: 0.34, alpha: 0.52)
        pad.strokeColor = SKColor(red: 0.14, green: 0.48, blue: 0.28, alpha: 0.36)
        pad.lineWidth = 2
        pad.position = position
        pad.setScale(scale)
        pad.zRotation = rotation
        backgroundLayer.addChild(pad)
    }

    private func buildInterface() {
        let topY = size.height - 76

        let scorePill = makePill(size: CGSize(width: 106, height: 44))
        scorePill.position = CGPoint(x: 59, y: topY)
        interfaceLayer.addChild(scorePill)

        scoreLabel = makeLabel(fontSize: 17)
        scoreLabel.verticalAlignmentMode = .center
        scorePill.addChild(scoreLabel)

        let timerPill = makePill(size: CGSize(width: 86, height: 44))
        timerPill.position = CGPoint(x: size.width / 2, y: topY)
        interfaceLayer.addChild(timerPill)

        timerLabel = makeLabel(fontSize: 18)
        timerLabel.verticalAlignmentMode = .center
        timerPill.addChild(timerLabel)

        let livesPill = makePill(size: CGSize(width: 82, height: 44))
        livesPill.position = CGPoint(x: size.width - 92, y: topY)
        interfaceLayer.addChild(livesPill)

        livesLabel = makeLabel(fontSize: 19)
        livesLabel.fontColor = SKColor(red: 0.93, green: 0.33, blue: 0.38, alpha: 1)
        livesLabel.verticalAlignmentMode = .center
        livesPill.addChild(livesLabel)

        let pauseButton = SKShapeNode(
            rectOf: CGSize(width: 44, height: 44),
            cornerRadius: 16
        )
        pauseButton.fillColor = SKColor.white.withAlphaComponent(0.72)
        pauseButton.strokeColor = SKColor.white.withAlphaComponent(0.72)
        pauseButton.position = CGPoint(x: size.width - 27, y: topY)
        pauseButton.name = Name.pause
        interfaceLayer.addChild(pauseButton)

        for x in [-4.5, 4.5] {
            let bar = SKShapeNode(
                rectOf: CGSize(width: 4.5, height: 16),
                cornerRadius: 2.25
            )
            bar.fillColor = SKColor(red: 0.12, green: 0.37, blue: 0.35, alpha: 1)
            bar.strokeColor = .clear
            bar.position.x = x
            pauseButton.addChild(bar)
        }
    }

    private func makePill(size: CGSize) -> SKShapeNode {
        let node = SKShapeNode(rectOf: size, cornerRadius: 17)
        node.fillColor = SKColor.white.withAlphaComponent(0.72)
        node.strokeColor = SKColor.white.withAlphaComponent(0.62)
        node.lineWidth = 1.5
        return node
    }

    private func makeLabel(fontSize: CGFloat) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = fontSize
        label.fontColor = SKColor(red: 0.11, green: 0.33, blue: 0.32, alpha: 1)
        return label
    }

    private func spawnBug(progress: Double) {
        let kind: BugNode.Kind
        let roll = Double.random(in: 0..<1)

        if roll < 0.64 {
            kind = .fly
        } else if roll < 0.90 {
            kind = .dragonfly
        } else {
            kind = .goldenFirefly
        }

        let bug = BugNode(kind: kind)
        let entersFromLeft = Bool.random()
        let margin: CGFloat = 42
        let startX = entersFromLeft ? -margin : size.width + margin
        let endX = entersFromLeft ? size.width + margin : -margin

        let minimumY = max(270, size.height * 0.34)
        let maximumY = max(minimumY + 30, size.height - 155)
        bug.position = CGPoint(
            x: startX,
            y: CGFloat.random(in: minimumY...maximumY)
        )
        worldLayer.addChild(bug)

        let speedMultiplier = CGFloat(1 + progress * 0.25)
        let duration = TimeInterval(
            (size.width + margin * 2) / (kind.speed * speedMultiplier)
        )
        let travel = SKAction.moveTo(x: endX, duration: duration)
        travel.timingMode = .linear

        bug.run(
            .sequence([
                travel,
                .run { [weak self, weak bug] in
                    guard let self, let bug else { return }
                    self.bugEscaped(bug)
                }
            ]),
            withKey: "travel"
        )
    }

    private func catchBug(_ bug: BugNode) {
        catchInProgress = true
        bug.isCaught = true
        bug.removeAction(forKey: "travel")

        let target = bug.position
        let start = frog.mouthPoint(in: worldLayer)
        let delta = CGPoint(x: target.x - start.x, y: target.y - start.y)
        let distance = hypot(delta.x, delta.y)
        let angle = atan2(delta.y, delta.x)

        let tonguePath = CGPath(
            roundedRect: CGRect(x: 0, y: -4, width: distance, height: 8),
            cornerWidth: 4,
            cornerHeight: 4,
            transform: nil
        )
        let tongue = SKShapeNode(path: tonguePath)
        tongue.fillColor = SKColor(red: 0.98, green: 0.43, blue: 0.57, alpha: 1)
        tongue.strokeColor = SKColor(red: 0.85, green: 0.27, blue: 0.43, alpha: 1)
        tongue.lineWidth = 1.5
        tongue.position = start
        tongue.zRotation = angle
        tongue.xScale = 0.001
        // Draw above the frog so the tongue visibly emerges from its open mouth.
        tongue.zPosition = 48

        frog.lean(toward: target)
        worldLayer.addChild(tongue)

        let extend = SKAction.scaleX(to: 1, duration: 0.12)
        extend.timingMode = .easeOut

        tongue.run(.sequence([
            extend,
            .run { [weak self, weak bug] in
                guard let self, let bug else { return }
                self.score += bug.kind.points
                self.updateScoreLabel()
                self.createCatchParticles(at: target, color: bug.kind.particleColor)
                self.performCatchHaptic()
                if self.soundEnabled {
                    self.run(Self.catchSound)
                }
                bug.playCaughtAnimation()
            },
            .wait(forDuration: 0.09),
            .scaleX(to: 0.001, duration: 0.14),
            .run { [weak self, weak bug, weak tongue] in
                bug?.removeFromParent()
                tongue?.removeFromParent()
                self?.frog.relax()
                self?.catchInProgress = false
            }
        ]))
    }

    private func bugEscaped(_ bug: BugNode) {
        guard phase == .running, !bug.isCaught else {
            bug.removeFromParent()
            return
        }

        bug.removeFromParent()
        lives -= 1
        updateLivesLabel(animated: true)
        frog.reactToMiss()
        performMissHaptic()

        if lives <= 0 {
            finishGame(reason: "The bugs got away!")
        }
    }

    private func createRipple(at position: CGPoint) {
        let ripple = SKShapeNode(ellipseOf: CGSize(width: 18, height: 8))
        ripple.strokeColor = SKColor.white.withAlphaComponent(0.70)
        ripple.fillColor = .clear
        ripple.lineWidth = 2
        ripple.position = position
        ripple.zPosition = 8
        worldLayer.addChild(ripple)

        let spread = SKAction.group([
            .scale(to: 3.8, duration: 0.48),
            .fadeOut(withDuration: 0.48)
        ])
        spread.timingMode = .easeOut
        ripple.run(.sequence([spread, .removeFromParent()]))
    }

    private func createCatchParticles(at position: CGPoint, color: SKColor) {
        for index in 0..<8 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
            particle.fillColor = index.isMultiple(of: 3) ? .white : color
            particle.strokeColor = .clear
            particle.position = position
            particle.zPosition = 44
            worldLayer.addChild(particle)

            let angle = (CGFloat(index) / 8) * (.pi * 2) + CGFloat.random(in: -0.18...0.18)
            let distance = CGFloat.random(in: 24...45)
            let destination = CGPoint(
                x: cos(angle) * distance,
                y: sin(angle) * distance
            )
            let burst = SKAction.group([
                .moveBy(x: destination.x, y: destination.y, duration: 0.30),
                .scale(to: 0.15, duration: 0.30),
                .fadeOut(withDuration: 0.30)
            ])
            burst.timingMode = .easeOut
            particle.run(.sequence([burst, .removeFromParent()]))
        }
    }

    private func showPause() {
        guard phase == .running else { return }
        phase = .paused
        worldLayer.isPaused = true
        lastUpdateTime = 0
        overlay = makeOverlay(
            title: "Pond Paused",
            subtitle: "The bugs will wait.",
            primaryTitle: "Resume",
            primaryName: Name.resume
        )
    }

    private func hidePause() {
        guard phase == .paused else { return }
        overlay?.removeFromParent()
        overlay = nil
        worldLayer.isPaused = false
        lastUpdateTime = 0
        phase = .running
    }

    private func finishGame(reason: String) {
        guard phase == .running else { return }
        phase = .gameOver
        worldLayer.isPaused = true
        onGameOver?(score)

        overlay = makeOverlay(
            title: "Round Over",
            subtitle: "\(reason)  Score: \(score)",
            primaryTitle: "Play Again",
            primaryName: Name.restart
        )
    }

    private func makeOverlay(
        title: String,
        subtitle: String,
        primaryTitle: String,
        primaryName: String
    ) -> SKNode {
        overlay?.removeFromParent()

        let overlayNode = SKNode()
        overlayNode.zPosition = 500
        interfaceLayer.addChild(overlayNode)

        let shade = SKShapeNode(rectOf: size)
        shade.position = CGPoint(x: size.width / 2, y: size.height / 2)
        shade.fillColor = SKColor(red: 0.06, green: 0.22, blue: 0.23, alpha: 0.30)
        shade.strokeColor = .clear
        overlayNode.addChild(shade)

        let panelWidth = min(size.width - 44, 350)
        let panel = SKShapeNode(
            rectOf: CGSize(width: panelWidth, height: 280),
            cornerRadius: 32
        )
        panel.fillColor = SKColor(red: 0.93, green: 0.98, blue: 0.91, alpha: 0.98)
        panel.strokeColor = SKColor.white.withAlphaComponent(0.85)
        panel.lineWidth = 2
        panel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        panel.setScale(0.84)
        panel.alpha = 0
        overlayNode.addChild(panel)

        let titleLabel = makeLabel(fontSize: 28)
        titleLabel.text = title
        titleLabel.position.y = 75
        titleLabel.verticalAlignmentMode = .center
        panel.addChild(titleLabel)

        let subtitleLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitleLabel.text = subtitle
        subtitleLabel.fontSize = 15
        subtitleLabel.fontColor = SKColor(red: 0.20, green: 0.40, blue: 0.37, alpha: 1)
        subtitleLabel.position.y = 36
        subtitleLabel.verticalAlignmentMode = .center
        panel.addChild(subtitleLabel)

        let primary = makeTextButton(
            title: primaryTitle,
            name: primaryName,
            color: SKColor(red: 0.20, green: 0.62, blue: 0.39, alpha: 1)
        )
        primary.position.y = -29
        panel.addChild(primary)

        let menu = makeTextButton(
            title: "Main Menu",
            name: Name.menu,
            color: SKColor(red: 0.25, green: 0.48, blue: 0.48, alpha: 1)
        )
        menu.position.y = -89
        panel.addChild(menu)

        let appear = SKAction.group([
            .scale(to: 1, duration: 0.22),
            .fadeIn(withDuration: 0.18)
        ])
        appear.timingMode = .easeOut
        panel.run(appear)

        return overlayNode
    }

    private func makeTextButton(
        title: String,
        name: String,
        color: SKColor
    ) -> SKShapeNode {
        let button = SKShapeNode(
            rectOf: CGSize(width: min(size.width - 100, 250), height: 48),
            cornerRadius: 18
        )
        button.fillColor = color
        button.strokeColor = color
        button.name = name

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = title
        label.fontSize = 17
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        button.addChild(label)
        return button
    }

    private func updateScoreLabel() {
        scoreLabel.text = "Score \(score)"

        let bounce = SKAction.sequence([
            .scale(to: 1.12, duration: 0.06),
            .scale(to: 1, duration: 0.10)
        ])
        scoreLabel.run(bounce, withKey: "scoreBounce")
    }

    private func updateLivesLabel(animated: Bool) {
        livesLabel.text = String(repeating: "♥", count: max(0, lives))

        guard animated else { return }
        let pulse = SKAction.sequence([
            .scale(to: 1.28, duration: 0.08),
            .scale(to: 1, duration: 0.14)
        ])
        livesLabel.run(pulse, withKey: "lifePulse")
    }

    private func updateTimerLabel() {
        let seconds = Int(ceil(timeRemaining))
        timerLabel.text = String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    private func bugAncestor(from node: SKNode) -> BugNode? {
        var candidate: SKNode? = node
        while let current = candidate {
            if let bug = current as? BugNode {
                return bug
            }
            candidate = current.parent
        }
        return nil
    }

    private func containsNamedNode(_ name: String, in nodes: [SKNode]) -> Bool {
        nodes.contains { node in
            var candidate: SKNode? = node
            while let current = candidate {
                if current.name == name {
                    return true
                }
                candidate = current.parent
            }
            return false
        }
    }

    private func performCatchHaptic() {
        #if canImport(UIKit)
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: 0.75)
        #endif
    }

    private func performMissHaptic() {
        #if canImport(UIKit)
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
        #endif
    }
}
