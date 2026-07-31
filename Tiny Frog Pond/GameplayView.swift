import SpriteKit
import SwiftUI

struct GameplayView: View {
    @Binding var highScore: Int
    let soundEnabled: Bool
    let returnToMenu: () -> Void

    @Environment(\.scenePhase) private var scenePhase
    @State private var scene = GameScene(size: CGSize(width: 390, height: 844))

    var body: some View {
        SpriteView(
            scene: scene,
            preferredFramesPerSecond: 60,
            options: [.ignoresSiblingOrder]
        )
        .ignoresSafeArea()
        .background(Color(red: 0.58, green: 0.84, blue: 0.84))
        .onAppear {
            scene.scaleMode = .resizeFill
            scene.soundEnabled = soundEnabled
            scene.onGameOver = { score in
                highScore = max(highScore, score)
            }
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
    }
}
