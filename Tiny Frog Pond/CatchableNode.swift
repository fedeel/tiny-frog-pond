import SpriteKit

enum CatchOutcome: Equatable {
    case points(Int)
    case heal(Int)
    case damage(Int)
}

enum CatchableCategory {
    case normalBug
    case heart
    case hazard
}

class CatchableNode: SKNode {
    let outcome: CatchOutcome
    let category: CatchableCategory
    let movementSpeed: CGFloat
    let feedbackColor: SKColor
    var isCaught = false

    init(
        outcome: CatchOutcome,
        category: CatchableCategory,
        movementSpeed: CGFloat,
        feedbackColor: SKColor
    ) {
        self.outcome = outcome
        self.category = category
        self.movementSpeed = movementSpeed
        self.feedbackColor = feedbackColor
        super.init()
        zPosition = 30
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
}
