import SpriteKit
import SwiftUI

struct GameplayView: View {
    @Binding private var highScore: Int
    private let soundEnabled: Bool
    private let frogPalette: FrogPalette
    @ObservedObject private var scoreboard: ScoreboardStore
    private let returnToMenu: () -> Void

    @Environment(\.scenePhase) private var scenePhase
    @State private var scene: GameScene
    @State private var pendingRun: CompletedRun?
    @State private var playerName = ""
    @State private var isResultSaved = false
    @FocusState private var isNameFocused: Bool

    init(
        highScore: Binding<Int>,
        soundEnabled: Bool,
        frogPalette: FrogPalette,
        scoreboard: ScoreboardStore,
        returnToMenu: @escaping () -> Void
    ) {
        _highScore = highScore
        self.soundEnabled = soundEnabled
        self.frogPalette = frogPalette
        self.scoreboard = scoreboard
        self.returnToMenu = returnToMenu

        let gameScene = GameScene(size: CGSize(width: 390, height: 844))
        gameScene.frogPalette = frogPalette
        _scene = State(initialValue: gameScene)
    }

    var body: some View {
        ZStack {
            SpriteView(
                scene: scene,
                preferredFramesPerSecond: 60,
                options: [.ignoresSiblingOrder]
            )
            .ignoresSafeArea()

            if let run = pendingRun {
                Color(red: 0.05, green: 0.19, blue: 0.20)
                    .opacity(0.34)
                    .ignoresSafeArea()

                GameOverCard(
                    run: run,
                    playerName: $playerName,
                    isNameFocused: $isNameFocused,
                    isSaved: isResultSaved,
                    save: savePendingRun,
                    playAgain: startAnotherRun,
                    showScoreboard: { isShowingScoreboard = true },
                    returnToMenu: returnToMenu
                )
                .padding(.horizontal, 22)
            }
        }
        .background(Color(red: 0.58, green: 0.84, blue: 0.84))
        .onAppear {
            scene.scaleMode = .resizeFill
            scene.soundEnabled = soundEnabled
            scene.onGameOver = receiveCompletedRun
            scene.onReturnToMenu = returnToMenu
        }
        .onChange(of: soundEnabled) { _, newValue in
            scene.soundEnabled = newValue
        }
        .onChange(of: scenePhase) { _, newValue in
            if newValue != .active {
                scene.pauseForInterruption()
            }
        }
        .onDisappear {
            scene.endSession()
        }
        .sheet(isPresented: $isShowingScoreboard) {
            ScoreboardView(scoreboard: scoreboard)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isNameFocused = false }
            }
        }
    }

    @State private var isShowingScoreboard = false

    private func receiveCompletedRun(_ run: CompletedRun) {
        highScore = max(highScore, run.score)
        pendingRun = run
        playerName = scoreboard.lastPlayerName
        isResultSaved = scoreboard.hasSaved(run)
        if playerName.isEmpty {
            isNameFocused = true
        }
    }

    private func savePendingRun() {
        guard let run = pendingRun,
              let entry = scoreboard.save(run: run, playerName: playerName) else { return }
        playerName = entry.playerName
        isResultSaved = true
        isNameFocused = false
    }

    private func startAnotherRun() {
        guard isResultSaved else { return }
        pendingRun = nil
        isNameFocused = false
        scene.restartGame()
    }
}

private struct GameOverCard: View {
    let run: CompletedRun
    @Binding var playerName: String
    var isNameFocused: FocusState<Bool>.Binding
    let isSaved: Bool
    let save: () -> Void
    let playAgain: () -> Void
    let showScoreboard: () -> Void
    let returnToMenu: () -> Void

    private var hasValidName: Bool {
        PlayerNameRules.normalize(playerName) != nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text("Run Over")
                    .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                    .foregroundStyle(Color(red: 0.10, green: 0.32, blue: 0.31))

                HStack(spacing: 22) {
                    resultValue(title: "Score", value: "\(run.score)")
                    resultValue(title: "Survived", value: formattedSurvivalTime(run.survivalTime))
                }

                VStack(alignment: .leading, spacing: 7) {
                    Text(isSaved ? "Result saved!" : "Save your pond record")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(Color(red: 0.16, green: 0.39, blue: 0.37))

                    TextField("Player name", text: $playerName)
                        .focused(isNameFocused)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .onSubmit { isNameFocused.wrappedValue = false }
                        .onChange(of: playerName) { _, value in
                            if value.count > PlayerNameRules.maximumLength {
                                playerName = String(value.prefix(PlayerNameRules.maximumLength))
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(.white, in: RoundedRectangle(cornerRadius: 14))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color(red: 0.20, green: 0.58, blue: 0.43).opacity(0.38), lineWidth: 1.5)
                        }
                        .disabled(isSaved)
                }

                if !isSaved {
                    Button("Save Result", action: save)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            Capsule().fill(Color(red: 0.20, green: 0.62, blue: 0.39))
                        )
                        .disabled(!hasValidName)
                        .opacity(hasValidName ? 1 : 0.48)
                } else {
                    HStack(spacing: 10) {
                        actionButton("Play Again", systemImage: "arrow.clockwise", action: playAgain)
                        actionButton("Top 10", systemImage: "trophy.fill", action: showScoreboard)
                    }

                    Button("Main Menu", action: returnToMenu)
                        .font(.system(.headline, design: .rounded, weight: .bold))
                        .foregroundStyle(Color(red: 0.18, green: 0.43, blue: 0.42))
                }
            }
            .padding(22)
        }
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: 360, maxHeight: 500)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(Color(red: 0.93, green: 0.98, blue: 0.91))
                .shadow(color: .black.opacity(0.16), radius: 18, y: 8)
        )
    }

    private func resultValue(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(.caption, design: .rounded, weight: .bold))
                .foregroundStyle(Color(red: 0.28, green: 0.48, blue: 0.46))
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .monospacedDigit()
                .foregroundStyle(Color(red: 0.10, green: 0.32, blue: 0.31))
        }
    }

    private func actionButton(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    Capsule().fill(Color(red: 0.24, green: 0.50, blue: 0.48))
                )
        }
        .buttonStyle(.plain)
    }
}
