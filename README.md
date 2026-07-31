# Tiny Frog Pond

Tiny Frog Pond is a small portrait iOS arcade game built with SwiftUI and
SpriteKit. Tap moving bugs before they escape, build a high score, and keep the
frog fed until the timer or your remaining lives run out.

The game includes:

- A 75-second arcade round with three lives
- Several bug types with different speeds and point values
- Increasing spawn pressure as the round progresses
- Frog, tongue, bug, particle, ripple, and interface animations
- Catch haptics and a short slurp sound
- Persistent high score and sound preference
- Pause, restart, and return-to-menu flows

## Architecture

The app has a small SwiftUI shell around a SpriteKit game:

- `Tiny_Frog_PondApp` is the application entry point.
- `ContentView` switches between the menu and gameplay and persists the high
  score and sound setting with `AppStorage`.
- `MainMenuView` draws the menu and its animated frog using SwiftUI.
- `GameplayView` embeds a `GameScene` inside a SwiftUI `SpriteView`. It passes
  settings into the scene and receives game-over and return-to-menu events
  through closures.
- `GameScene` owns the game loop and round state: spawning, input, score, lives,
  timer, pause state, catch effects, and game-over overlays.
- `BugNode` encapsulates bug appearance, movement details, point values, and
  caught animations.
- `FrogNode` encapsulates the in-game frog, lily pad, idle motion, reactions,
  and mouth states.

There are no third-party dependencies. SwiftUI handles navigation and
persistent UI state, while SpriteKit handles the real-time scene and animation
work.

## Gameplay flow

1. `ContentView` presents the menu and creates the gameplay view when Play is
   tapped.
2. `GameScene.update(_:)` advances the timer and spawns bugs at progressively
   shorter intervals.
3. A successful tap extends the frog's tongue, awards points, plays feedback,
   and removes the caught bug.
4. An escaped bug removes a life.
5. The round ends when time expires or all lives are lost.
