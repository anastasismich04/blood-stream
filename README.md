# BLOOD STREAM

Godot 4.8 project. Standalone desktop game.

## Run
From the `GAME` folder:
- `run_game.bat`: play
- `open_editor.bat`: open in the Godot editor
- `run_tests.bat`: headless checks (should end `N passed, 0 failed`)

## Layout
```
scripts/autoload/   always-loaded systems
  game_state.gd       flags, location, input mode (MENU/EXPLORE/DIALOGUE/...)
  save_manager.gd     JSON save slot, safe write via temp file
  input_manager.gd    default keys + player rebinds (user://settings.cfg)
  dialogue_manager.gd branching dialogue from data/dialogue/*.json
  scene_router.gd     scene changes with fade
scenes/menus/       main menu, settings (key rebinding)
scenes/intro/       introduction (placeholder for now)
scripts/core/       scene_paths.gd: every scene path in one place
scripts/ui/         palette, heartbeat pulse, menu list, flesh background, blood drip
scripts/            player, world scripts (coming)
data/dialogue/      conversation files (edit text here, not in code)
assets/             sprites, tilesets, backgrounds, ui, fonts, audio
tests/              headless test runner
```

## Pixel spec
- Internal resolution 320x180, integer scaling (x4 = 1280x720, x6 = 1080p).
- Nearest-neighbour filtering, pixel snapping on.
- Art is drawn at 1:1 for 320x180. Planned sizes: tiles 16x16, characters about 16x32.

## Look: "Flesh"
Colours live only in `scripts/ui/palette.gd`. Everything that throbs reads
`Heartbeat.intensity()` so it all beats together. Font: Silkscreen (OFL, see
`assets/fonts/Silkscreen-OFL.txt`), imported without antialiasing.

## Key rules
- Actions live at the same time can't share a key; rebinding swaps them.
- Movement and dialogue may share keys (W/S), since they never run together.
- Escape is reserved for Pause. Arrows/Enter/Escape always work in menus.

## Input rule
Movement only runs when `GameState.can_move()` (mode EXPLORE). Dialogue keys share
W/S with movement but only act in DIALOGUE mode, so talking never moves Derrick.
