import Foundation
import Combine
import SpriteKit
import SwiftUI

enum GameplayTuning {
    static let maximumHealth = 4
    static let startingHealth = maximumHealth
    static let normalBugBaseSpawnInterval: TimeInterval = 1.28
    static let ladybugUnlockTime: TimeInterval = 60
    static let jewelBeetleUnlockTime: TimeInterval = 120

    static let heartEligibilityTime: TimeInterval = 30
    static let heartMinimumDelay: TimeInterval = 9
    static let heartMaximumDelay: TimeInterval = 16
    static let heartMovementSpeed: CGFloat = 86

    static let hazardEligibilityTime: TimeInterval = 45
    static let hazardMinimumDelay: TimeInterval = 11
    static let hazardMaximumDelay: TimeInterval = 19
    static let hazardMovementSpeed: CGFloat = 104

    enum DensityStage: String, CaseIterable {
        case normal
        case rush
        case maximum

        var multiplier: Double {
            switch self {
            case .normal: 1
            case .rush: 1.5
            case .maximum: 2
            }
        }

        var maximumActiveNormalBugs: Int {
            switch self {
            case .normal: 5
            case .rush: 8
            case .maximum: 10
            }
        }

        var indicatorText: String? {
            switch self {
            case .normal: nil
            case .rush: "Bug Rush ×1.5"
            case .maximum: "Bug Rush ×2"
            }
        }
    }

    static func densityStage(at activeTime: TimeInterval) -> DensityStage {
        if activeTime >= jewelBeetleUnlockTime {
            return .maximum
        }
        if activeTime >= ladybugUnlockTime {
            return .rush
        }
        return .normal
    }

    static func normalBugSpawnInterval(at activeTime: TimeInterval) -> TimeInterval {
        normalBugBaseSpawnInterval / densityStage(at: activeTime).multiplier
    }

    static func ladybugsAreUnlocked(at activeTime: TimeInterval) -> Bool {
        activeTime >= ladybugUnlockTime
    }

    static func jewelBeetlesAreUnlocked(at activeTime: TimeInterval) -> Bool {
        activeTime >= jewelBeetleUnlockTime
    }

    static func heartsAreEligible(at activeTime: TimeInterval) -> Bool {
        activeTime >= heartEligibilityTime
    }

    static func hazardsAreEligible(at activeTime: TimeInterval) -> Bool {
        activeTime >= hazardEligibilityTime
    }

    static func clampedHealth(_ health: Int) -> Int {
        min(maximumHealth, max(0, health))
    }

    static func health(afterHealing amount: Int, from health: Int) -> Int {
        clampedHealth(health + amount)
    }

    static func health(afterDamage amount: Int, from health: Int) -> Int {
        clampedHealth(health - amount)
    }
}

struct FrogPalette: Identifiable, CaseIterable, Hashable {
    struct Shade: Hashable {
        let red: Double
        let green: Double
        let blue: Double

        var color: Color {
            Color(red: red, green: green, blue: blue)
        }

        var spriteColor: SKColor {
            SKColor(
                red: CGFloat(red),
                green: CGFloat(green),
                blue: CGFloat(blue),
                alpha: 1
            )
        }
    }

    let id: String
    let name: String
    let base: Shade
    let light: Shade
    let dark: Shade

    static let classic = FrogPalette(
        id: "classic",
        name: "Classic green",
        base: Shade(red: 0.32, green: 0.71, blue: 0.38),
        light: Shade(red: 0.55, green: 0.83, blue: 0.46),
        dark: Shade(red: 0.10, green: 0.32, blue: 0.23)
    )
    static let mint = FrogPalette(
        id: "mint",
        name: "Mint",
        base: Shade(red: 0.35, green: 0.78, blue: 0.62),
        light: Shade(red: 0.65, green: 0.91, blue: 0.74),
        dark: Shade(red: 0.08, green: 0.34, blue: 0.27)
    )
    static let skyBlue = FrogPalette(
        id: "skyBlue",
        name: "Sky blue",
        base: Shade(red: 0.34, green: 0.68, blue: 0.86),
        light: Shade(red: 0.62, green: 0.84, blue: 0.94),
        dark: Shade(red: 0.09, green: 0.29, blue: 0.42)
    )
    static let lavender = FrogPalette(
        id: "lavender",
        name: "Lavender",
        base: Shade(red: 0.64, green: 0.55, blue: 0.84),
        light: Shade(red: 0.82, green: 0.74, blue: 0.93),
        dark: Shade(red: 0.28, green: 0.20, blue: 0.43)
    )
    static let coral = FrogPalette(
        id: "coral",
        name: "Coral",
        base: Shade(red: 0.91, green: 0.43, blue: 0.42),
        light: Shade(red: 0.98, green: 0.67, blue: 0.58),
        dark: Shade(red: 0.43, green: 0.15, blue: 0.17)
    )

    static let allCases: [FrogPalette] = [
        .classic,
        .mint,
        .skyBlue,
        .lavender,
        .coral
    ]

    static func palette(withID id: String) -> FrogPalette {
        allCases.first(where: { $0.id == id }) ?? .classic
    }
}

struct CompletedRun: Identifiable, Equatable {
    let id: UUID
    let score: Int
    let survivalTime: TimeInterval

    init(id: UUID = UUID(), score: Int, survivalTime: TimeInterval) {
        self.id = id
        self.score = score
        self.survivalTime = survivalTime
    }
}

enum PlayerNameRules {
    static let maximumLength = 16

    static func normalize(_ name: String) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let limited = String(trimmed.prefix(maximumLength))
        guard limited.unicodeScalars.contains(where: isVisible) else { return nil }
        return limited
    }

    private nonisolated static func isVisible(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.properties.generalCategory {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter,
             .otherLetter, .decimalNumber, .letterNumber, .otherNumber,
             .connectorPunctuation, .dashPunctuation, .openPunctuation,
             .closePunctuation, .initialPunctuation, .finalPunctuation,
             .otherPunctuation, .mathSymbol, .currencySymbol, .modifierSymbol,
             .otherSymbol:
            return true
        default:
            return false
        }
    }
}

struct ScoreboardEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let runID: UUID
    let playerName: String
    let score: Int
    let survivalTime: TimeInterval
    let createdAt: Date
}

struct ScoreboardRanking {
    static let maximumEntries = 10

    static func ranked(_ entries: [ScoreboardEntry]) -> [ScoreboardEntry] {
        Array(entries.sorted(by: ranksBefore).prefix(maximumEntries))
    }

    private nonisolated static func ranksBefore(_ lhs: ScoreboardEntry, _ rhs: ScoreboardEntry) -> Bool {
        if lhs.score != rhs.score {
            return lhs.score > rhs.score
        }
        if lhs.survivalTime != rhs.survivalTime {
            return lhs.survivalTime > rhs.survivalTime
        }
        if lhs.createdAt != rhs.createdAt {
            return lhs.createdAt < rhs.createdAt
        }
        return lhs.id.uuidString < rhs.id.uuidString
    }
}

@MainActor
final class ScoreboardStore: ObservableObject {
    @Published private(set) var entries: [ScoreboardEntry]
    @Published private(set) var lastSavedEntryID: UUID?

    private enum Key {
        static let entries = "tinyFrogPond.scoreboardEntries"
        static let savedRunIDs = "tinyFrogPond.savedRunIDs"
        static let lastPlayerName = "tinyFrogPond.lastPlayerName"
    }

    private let defaults: UserDefaults
    private var savedRunIDs: Set<UUID>

    var lastPlayerName: String {
        defaults.string(forKey: Key.lastPlayerName) ?? ""
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        entries = Self.decode([ScoreboardEntry].self, forKey: Key.entries, from: defaults) ?? []
        let savedIDs = Self.decode([UUID].self, forKey: Key.savedRunIDs, from: defaults) ?? []
        savedRunIDs = Set(savedIDs)
        entries = ScoreboardRanking.ranked(entries)
    }

    func hasSaved(_ run: CompletedRun) -> Bool {
        savedRunIDs.contains(run.id)
    }

    @discardableResult
    func save(run: CompletedRun, playerName: String, now: Date = Date()) -> ScoreboardEntry? {
        guard !hasSaved(run), let normalizedName = PlayerNameRules.normalize(playerName) else {
            return nil
        }

        let entry = ScoreboardEntry(
            id: UUID(),
            runID: run.id,
            playerName: normalizedName,
            score: run.score,
            survivalTime: run.survivalTime,
            createdAt: now
        )
        entries = ScoreboardRanking.ranked(entries + [entry])
        savedRunIDs.insert(run.id)
        lastSavedEntryID = entry.id
        defaults.set(normalizedName, forKey: Key.lastPlayerName)
        persist()
        return entry
    }

    private func persist() {
        let encoder = JSONEncoder()
        if let entryData = try? encoder.encode(entries) {
            defaults.set(entryData, forKey: Key.entries)
        }
        if let savedIDData = try? encoder.encode(Array(savedRunIDs)) {
            defaults.set(savedIDData, forKey: Key.savedRunIDs)
        }
    }

    private static func decode<T: Decodable>(
        _ type: T.Type,
        forKey key: String,
        from defaults: UserDefaults
    ) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

func formattedSurvivalTime(_ time: TimeInterval) -> String {
    let seconds = max(0, Int(time.rounded(.down)))
    return String(format: "%d:%02d", seconds / 60, seconds % 60)
}
