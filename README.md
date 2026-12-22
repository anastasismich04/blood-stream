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
  display_manager.gd  window / fullscreen (F11)
  inventory.gd        held items (ids live in GameState so they save)
  game_ui.gd          dialogue box, toasts, overlay stack (inventory, documents, pause)
scenes/menus/       main menu, settings (key rebinding)
scenes/cinematics/  apple opening, Derrick's monologue, the drive to the City
scenes/locations/   playable places: office, street, city_motel, motel_room
scenes/player/      Derrick
scripts/core/       scene_paths.gd: every scene path in one place
scripts/ui/         palette, fonts, heartbeat, menu list, dialogue box, document
                    viewer, inventory screen, pause, narration player, skip control
scripts/player/     movement + animation, interaction reach
scripts/world/      Location (base for every place: save position, spawn points,
                    follow camera), Prop, Interactable, NPC, TriggerZone,
                    RoomBounds, FlickerLight, FogLayer, Walker, NeonSign,
                    one script per place
scripts/audio/      ambience.gd: synthesised wind/drone/engine/hum until real audio
scripts/cinematics/ apple cinematic, blood stream, narration scene
tools/              generate_placeholders.gd (office/opening art),
                    generate_world_art.gd (street, car, NPCs, road, City, motel)
data/dialogue/      conversations (Derrick's lines, examine text)
data/narration/     cinematic narration (apple lines + cue times, monologues)
data/documents/     readable documents (the contract)
data/items/         item definitions (name, icon, description, document)
assets/             sprites, tilesets, backgrounds, ui, fonts, audio
tests/              headless test runner
```

## Pixel spec
- Internal resolution 320x180, integer scaling (x4 = 1280x720, x6 = 1080p).
- Nearest-neighbour filtering, pixel snapping on.
- Art is drawn at 1:1 for 320x180. Planned sizes: tiles 16x16, characters about 16x32.

## The opening
New Game -> apple cinematic -> Derrick's monologue -> office (he walks in) ->
player explores -> E at the desk reads the contract -> it goes into the
inventory for good (I to reread). Hold SPACE skips a cutscene; tap SPACE
speeds up text. F11 toggles fullscreen (also in Settings > Display); the
window starts maximized. Saves happen on reaching the office, after taking the
contract, and on "Save and quit". Continue returns to the office.

## After the office
Gear up (revolver in the desk drawer, papers in the coat) -> door -> street:
Derrick steps out, walks past three neighbours (Corwin, Nell, Toby) whose
conversation about the rising deaths plays when he gets near (TriggerZone);
E on each of them for a line more -> E at his car's driver door -> the drive
(journey.tscn, cinematic, hold SPACE skips) -> City: the car pulls up at the
motel, Derrick gets out -> E at the motel entrance -> room six (his base for
now; bed, desk, wardrobe are placeholders for later features).
Autosaves: on the street, after overhearing, on arrival in the City, on
entering the motel room. Every place remembers Derrick's position on save.
Moving between places: `Location.leave_to(path, spawn)`; spawn names are
Marker2D nodes under each scene's `Spawns`.

## Art slots (replace the PNG, keep size/layout)
- `assets/sprites/characters/derrick_sheet.png` 64x128: 4 walk frames x 4 rows
  (down, left, right, up), 16x32 per frame. Frame 0 = idle.
- `assets/backgrounds/office_room.png` 320x180: floor, walls, window, door.
- `assets/sprites/props/office/*.png`: one file per prop. A prop's node position
  is its base (floor contact), so taller art just grows upward.
- `assets/backgrounds/apple_scene.png` 320x360 (sky top, grass bottom),
  `apple_grass_front.png` 320x36, `sprites/props/apple.png` 9x10.
- `assets/ui/document_paper.png` 232x172, `wax_seal.png`, `icons/*.png` 16x16.
- `assets/backgrounds/street_outside_office.png`, `city_motel.png` 480x180
  (wider than the screen: the camera follows Derrick), `motel_room.png` 320x180.
- `assets/backgrounds/road/*.png`: sky 320x180, city_silhouette 200x90, and
  layers that tile sideways (hills, roadside 640x80, posts, road).
- `assets/sprites/characters/npc_*.png`, `city_resident.png` 32x32: two 16x32
  frames (idle breathing / walking).
- `assets/sprites/props/world/*.png`: street and motel props, `car_side.png`
  60x26 and `car_side_drive.png` 120x26 (two frames, wheels turning).
The blood stream, rain, fog, neon signs and city lights are drawn in code.
Both generators in `tools/` OVERWRITE their files: don't run them after real
art is in.

## Look: "Flesh"
Colours live only in `scripts/ui/palette.gd`. Everything that throbs reads
`Heartbeat.intensity()` so it all beats together. Fonts (all OFL, licences in
`assets/fonts/`), imported without antialiasing: Silkscreen for UI,
Jersey 10 at 2x (size 20) for anything read, Jacquarda Bastarda 9 for document
headings. Silkscreen stays crisp at multiples of 8 (8/16/24/32).
All dialogue and inner monologue use the same text box (`dialogue_box.gd`):
two lines per page, `TextPager` splits long lines into pages.

## Key rules
- Actions live at the same time can't share a key; rebinding swaps them.
- Movement and dialogue may share keys (W/S), since they never run together.
- Escape is reserved for Pause. Arrows/Enter/Escape always work in menus.

## Input rule
Movement only runs when `GameState.can_move()` (mode EXPLORE). Dialogue keys share
W/S with movement but only act in DIALOGUE mode, so talking never moves Derrick.
