import XCTest
@testable import Tiny_Frog_Pond

@MainActor
final class GameplayLogicTests: XCTestCase {
    func testNewGameHealthAndClamping() {
        XCTAssertEqual(GameplayTuning.startingHealth, 4)
        XCTAssertEqual(GameplayTuning.maximumHealth, 4)
        XCTAssertEqual(GameplayTuning.clampedHealth(99), 4)
        XCTAssertEqual(GameplayTuning.clampedHealth(-99), 0)
    }

    func testHeartHealsExactlyOneWithoutExceedingMaximum() {
        XCTAssertEqual(GameplayTuning.health(afterHealing: 1, from: 2), 3)
        XCTAssertEqual(GameplayTuning.health(afterHealing: 1, from: 4), 4)
    }

    func testHazardDealsExactlyTwoAndCanCauseGameOver() {
        XCTAssertEqual(GameplayTuning.health(afterDamage: 2, from: 4), 2)
        XCTAssertEqual(GameplayTuning.health(afterDamage: 2, from: 1), 0)
    }

    func testSpecialObjectsHaveExplicitNonScoringOutcomes() {
        XCTAssertEqual(SpecialCatchableNode(kind: .heart).outcome, .heal(1))
        XCTAssertEqual(SpecialCatchableNode(kind: .angryWasp).outcome, .damage(2))
        XCTAssertEqual(BugNode(kind: .ladybug).outcome, .points(3))
        XCTAssertEqual(BugNode(kind: .jewelBeetle).outcome, .points(4))
    }

    func testDensityBoundariesAndSpawnCadence() {
        XCTAssertEqual(GameplayTuning.densityStage(at: 0), .normal)
        XCTAssertEqual(GameplayTuning.densityStage(at: 59.999), .normal)
        XCTAssertEqual(GameplayTuning.densityStage(at: 60), .rush)
        XCTAssertEqual(GameplayTuning.densityStage(at: 119.999), .rush)
        XCTAssertEqual(GameplayTuning.densityStage(at: 120), .maximum)
        XCTAssertEqual(GameplayTuning.densityStage(at: 999), .maximum)

        XCTAssertEqual(
            GameplayTuning.normalBugSpawnInterval(at: 60),
            GameplayTuning.normalBugBaseSpawnInterval / 1.5,
            accuracy: 0.000_001
        )
        XCTAssertEqual(
            GameplayTuning.normalBugSpawnInterval(at: 120),
            GameplayTuning.normalBugBaseSpawnInterval / 2,
            accuracy: 0.000_001
        )
    }

    func testDensityDoesNotChangeIndividualMovementSpeed() {
        let flySpeed = BugNode.Kind.fly.speed
        _ = GameplayTuning.normalBugSpawnInterval(at: 0)
        _ = GameplayTuning.normalBugSpawnInterval(at: 60)
        _ = GameplayTuning.normalBugSpawnInterval(at: 120)
        XCTAssertEqual(BugNode.Kind.fly.speed, flySpeed)
        XCTAssertEqual(BugNode.Kind.ladybug.speed, 112)
        XCTAssertEqual(BugNode.Kind.jewelBeetle.speed, 140)
    }

    func testUnlockTimeline() {
        XCTAssertFalse(GameplayTuning.heartsAreEligible(at: 29.999))
        XCTAssertTrue(GameplayTuning.heartsAreEligible(at: 30))
        XCTAssertFalse(GameplayTuning.hazardsAreEligible(at: 44.999))
        XCTAssertTrue(GameplayTuning.hazardsAreEligible(at: 45))
        XCTAssertFalse(GameplayTuning.ladybugsAreUnlocked(at: 59.999))
        XCTAssertTrue(GameplayTuning.ladybugsAreUnlocked(at: 60))
        XCTAssertFalse(GameplayTuning.jewelBeetlesAreUnlocked(at: 119.999))
        XCTAssertTrue(GameplayTuning.jewelBeetlesAreUnlocked(at: 120))
    }

    func testNameNormalization() {
        XCTAssertNil(PlayerNameRules.normalize(""))
        XCTAssertNil(PlayerNameRules.normalize("  \n  "))
        XCTAssertNil(PlayerNameRules.normalize("\u{200B}"))
        XCTAssertNil(PlayerNameRules.normalize(String(repeating: "\u{200B}", count: 16) + "A"))
        XCTAssertEqual(PlayerNameRules.normalize("  Lily Hopper  "), "Lily Hopper")
        XCTAssertEqual(PlayerNameRules.normalize("12345678901234567890"), "1234567890123456")
    }

    func testRankingUsesScoreThenSurvivalTimeAndKeepsTen() {
        let baseDate = Date(timeIntervalSince1970: 100)
        let lowTime = makeEntry(name: "Low time", score: 10, time: 40, date: baseDate)
        let highTime = makeEntry(name: "High time", score: 10, time: 50, date: baseDate)
        let highScore = makeEntry(name: "High score", score: 11, time: 1, date: baseDate)

        let ranked = ScoreboardRanking.ranked([lowTime, highTime, highScore])
        XCTAssertEqual(ranked.map(\.playerName), ["High score", "High time", "Low time"])

        let many = (0..<12).map {
            makeEntry(name: "Player \($0)", score: $0, time: 10, date: baseDate)
        }
        XCTAssertEqual(ScoreboardRanking.ranked(many).count, 10)
        XCTAssertEqual(ScoreboardRanking.ranked(many).first?.score, 11)
        XCTAssertEqual(ScoreboardRanking.ranked(many).last?.score, 2)
    }

    func testCompletedRunCannotBeSavedTwice() throws {
        let suiteName = "GameplayLogicTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = ScoreboardStore(defaults: defaults)
        let run = CompletedRun(score: 20, survivalTime: 75)
        XCTAssertNotNil(store.save(run: run, playerName: "Frog Fan"))
        XCTAssertNil(store.save(run: run, playerName: "Frog Fan"))
        XCTAssertEqual(store.entries.count, 1)
    }

    private func makeEntry(
        name: String,
        score: Int,
        time: TimeInterval,
        date: Date
    ) -> ScoreboardEntry {
        ScoreboardEntry(
            id: UUID(),
            runID: UUID(),
            playerName: name,
            score: score,
            survivalTime: time,
            createdAt: date
        )
    }
}
