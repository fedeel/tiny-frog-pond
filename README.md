# Tiny Frog Pond

Tiny Frog Pond is a small portrait iOS arcade game built with SwiftUI and
SpriteKit. It has no third-party dependencies or external art pipeline.

## How it is put together

- `ContentView` owns the menu/game route plus the two persisted `AppStorage`
  values: high score and sound preference.
- `MainMenuView` is regular SwiftUI. `GameplayView` embeds one `GameScene` in a
  SwiftUI `SpriteView` and passes game-over/menu events back through closures.
- `GameScene.update(_:)` is the game loop. It counts down the 75-second round,
  gradually shortens the spawn interval, and creates `BugNode` instances.
- The scene receives taps in `touchesBegan`. It walks up from each hit SpriteKit
  shape to find its containing `BugNode`; a tap elsewhere creates a ripple.
- SpriteKit action sequences move bugs, flap wings, blink and bob the frog,
  extend/retract its tongue, pop caught bugs, and animate overlays.
- `GameScene` directly owns score, three lives, the timer, pause state, and game
  over. Escaped bugs remove a life. A round ends at zero lives or zero time.

## Useful tuning points

- Pond and interface colors: `GameScene.buildBackground()` and
  `MainMenuView`.
- Bug colors, point values, and base speeds: `BugNode.Kind`.
- Spawn probabilities and gentle difficulty increase:
  `GameScene.spawnBug(progress:)` and `GameScene.update(_:)`.
- Round length: `GameScene.roundDuration`.
- Frog construction and idle motion: `FrogNode`.

## Sensible future experiments

- Add a few small, original catch/miss sound files.
- Tune spawn probabilities after short play sessions.
- Try alternate water palettes or particle shapes.
- Add a brief first-play hint that disappears after the first catch.
