# BLOOD STREAM

Godot 4.8 project. Standalone desktop game.

## How to download and play
You need a Windows PC. There is nothing to install, and you don't need Godot
or a GitHub account.

1. **[Download BloodStream-Windows.zip](https://github.com/anastasismich04/blood-stream/releases/latest/download/BloodStream-Windows.zip)**
2. Open your Downloads folder, right-click the zip and choose **Extract All**.
3. In the folder that opens, double-click **BloodStream.exe**.

**"Windows protected your PC"?** That shows up because the game isn't signed.
Click **More info**, then **Run anyway**.

**Don't use the green Code button** at the top of this page: that downloads the
source files, not the game.

**Updating:** download the zip again and replace the old folder. Your save is
kept somewhere else, so you won't lose it.

| Key | |
|---|---|
| W A S D | Walk |
| E | Use, talk, open doors |
| Space | Next line, choose |
| I | What you're carrying |
| Esc | Pause |
| F11 | Full screen |

The mouse works in menus too, and you can change the keys in Settings.
Older versions are on the
[Releases page](https://github.com/anastasismich04/blood-stream/releases).

## Run from source
Import `project.godot` in Godot 4.8 and press F5. Tests:
`godot --headless --path . res://tests/test_runner.tscn` and `test_city.tscn`.

## Make a Windows build
Install Godot's export templates once (Editor > Manage Export Templates), then:
`godot --headless --path . --export-release Windows builds/BloodStream.exe`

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
  wallet.gd           money: prices, wages, rent, ledger
  investigation.gd    notes, trust and suspicion; "needs"/"effects" in dialogue
  game_ui.gd          dialogue box, toasts, overlay stack (inventory, documents, desk, pause)
scenes/menus/       main menu, settings (key rebinding)
scenes/cinematics/  apple opening, Derrick's monologue, the drive to the City,
                    the ending
scenes/locations/   playable places: office, street, city_motel,
                    motel_room, tallow_street, bar
scenes/player/      Derrick
scripts/core/       scene_paths.gd: every scene path in one place;
                    endings.gd: which ending, and which have been found
scripts/ui/         palette, fonts, heartbeat, menu list, dialogue box, cutscene
                    pictures, document viewer, inventory screen, desk (PrepScreen + PrepSection),
                    pause, narration player, skip control, end card
scripts/player/     movement + animation, interaction reach
scripts/world/      Location (base for every place: save position, spawn points,
                    follow camera), Prop, Interactable, NPC, TriggerZone,
                    RoomBounds, StreetExit,
                    Doorway (a door that swings), FlickerLight, FogLayer, Walker, NeonSign,
                    one script per place
scripts/audio/      ambience.gd: synthesised wind/drone/engine/hum per place
scripts/cinematics/ apple cinematic, blood stream, narration scene, ending
tools/              generate_placeholders.gd (office/opening art),
                    generate_world_art.gd (street, car, NPCs, road, City, motel),
                    generate_city_art.gd (Tallow Street, bar, townspeople, map),
                    generate_cutscenes.gd (cutscene pictures),
                    generate_icon.gd (the game's icon);
                    pixel_art.gd and cutscene_art.gd hold the helpers they share,
                    hand_art.gd draws every hand and arm_art.gd every sleeve
data/dialogue/      conversations (Derrick's lines, examine text)
data/narration/     cinematic narration (apple lines + cue times, monologues)
data/intel/         notes Derrick can collect, and the blanks in Harlequin's file
data/economy/       every price, wage and the rent, in one file
data/map/           places on the desk map, and the flag that reveals each
data/story/         questions, "Where was I?", the endings, the credits
data/documents/     readable documents (contract, papers, newspaper, letters)
data/items/         item definitions (name, icon, description, document)
assets/             sprites, tilesets, backgrounds, ui, fonts, audio
tests/              headless checks: test_runner.tscn (-- units | story | doors) and
                    test_city.tscn (-- city | evening | pell ... the full list is
                    at the top of test_city.gd); parts can run at the same
                    time; capture*.tscn take screenshots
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
Derrick steps out, walks past three neighbours (Corwin, Nell, Wes) whose
conversation about the rising deaths plays when he gets near (TriggerZone);
E on each of them for a line more -> E at his car's driver door -> the drive
(journey.tscn, cinematic, hold SPACE skips) -> City: the car pulls up at the
motel, Derrick gets out -> E at the motel entrance -> room six (his base for
now; bed, desk, wardrobe are placeholders for later features).
Autosaves: on the street, after overhearing, on arrival in the City, on
entering the motel room. Every place remembers Derrick's position on save.
Moving between places: `Location.leave_to(path, spawn)`; spawn names are
Marker2D nodes under each scene's `Spawns`.

## The first evening
Desk in room six (first time: bag down, contract, what it leaves out) -> the
desk screen -> the block's right-hand edge leads to Tallow Street (shut until
he has been at the desk) -> shops, neighbours, paper, square -> the Mute Bell ->
a drink from Tomas -> Odile Crane -> a name (Ansel Rook) -> back to room six.
Ways to the name: pay Odile (25), fetch her notebook (pay her tab, or promise
Tomas wine under the false name), or use the letter in her coat. Two wrong
answers and she stops talking; then Tomas has a thinner version of the lead.
These places save after any conversation that changed something.

### Adding an informant
1. Notes in `data/intel/intel.json` (subject: harlequin / city / people;
   Harlequin's also have a slot, one line of his file).
2. A conversation in `data/dialogue/`. Choices can have `cost`, `needs`
   (money, item, intel, trust, suspicion, calm) and `effects` (learn, give,
   take, money, trust, suspicion). Full list at the top of `investigation.gd`.
   Always leave one choice with no conditions, five at most on screen.
3. An NPC in the scene with that `dialogue_id`. `test_city.tscn` checks every
   conversation for dead links, unknown ids and answers that don't fit.
New desk tab: one line in `PrepSection.all()`. New street: a `Location`
scene plus a `StreetExit` on each side.

### People on the desk
`data/people/profiles.json` holds Derrick's file on each main character: role,
where to find them, his read of them, what he knows, and loose ends (things
still worth asking or doing). Notes and loose ends take the same `requires` /
`needs` as dialogue, so they appear when learned and go when done or too late.
New person: an entry there plus `assets/ui/photos/<id>.png`. Tests fail if a
photo, note or flag is missing.

## Ansel Rook (from night two)
Look at the columns building and wait -> he comes out and sits on the step.
Ways in: ask about his wife (free), bring wine from Tomas, or use the ribbon on
the third door of Tallow Street. Mentioning his debt loses the night. After
that he's there every night with something new to say (`rook.json`: v1, v2,
v_sit; add visits there). People who come and go use NPC `here_flag` /
`gone_flag`. Three oddities about him are planted and deliberately unexplained.

## Secretary Pell (the sleep after Rook helps)
A card on the nightstand -> the main doors between the columns -> the
Appointments Office -> a polite no. After the next sleep his letters arrive:
dearer rent (`rent_raised`), Tomas, Odile. Once both have been seen the doors
open for a second meeting. Who Derrick names at the end of the first one
(`named_tomas` / `named_odile` / `named_nobody`) changes how it lands.
### The favour
One sleep after the second meeting a second card arrives: Pell wants one name
from the Bell. Derrick can talk it over with Tomas and Odile first
(`tomas_told`, `odile_offered`), then name one of them (`gave_name`), lie
(`gave_lie`) or refuse (`gave_nothing`). After the next sleep it lands
(`favour_landed`): a reward or a fine, and a different reaction from each of
them. Fines are `"effects": { "fine": "id" }`; what he can't pay goes on the slate.
Props can change with the story: `changed_texture` + `changed_by` on `Prop`.

### The licence and the last hour
Next sleep: a note from Pim (`pim_note`) -> Pim -> Pell (`plan_idea`) -> two
errands in any order: Rook (`pell_written`) and the bell, rung by Tomas or Odile
(`bell_set`) -> sleep (`pell_night`) -> the main doors. That visit is a scene,
played by `scripts/world/appointments.gd`; every other visit is a normal room.
Afterwards: `pell_dead`, and `rook_secretary` from the next sleep.
`office_empty` hides the guards and petitioners for the night.
A profile can change with the story: `changes` in `profiles.json`.

### The funeral
The sleep after Rook shows him the diary: a black-edged card (`funeral_card`,
`at_funeral`) -> the far end of Tallow Street -> the Assembly steps. He can talk
to everyone first; taking his place starts the service, a scene played by
`scripts/world/assembly.gd`. It ends with the Inspector's question. The answer
is one of `alibi_bed` / `_tomas` / `_odile` / `_rook` / `_steps`; whoever he named
can be asked to back it up (`alibi_told`, then `alibi_ok` or `alibi_bad`).
While `at_funeral` is set, the mourners are away from the street and the bar is shut.

### The Inspector's visit
The next sleep she knocks (`motel_wake_visit`; the scene is `_visit()` in
`motel_room.gd`). Before opening he hides the revolver (`gun_board` / `_bed` /
`_coat`), and anyone he named but never spoke to can't back him up. Rook wants to
confess: let him (`blamed_rook`), or say it wasn't him (`cleared_rook`) and give a
reason (`vera_gloves`, `blamed_dead`, `vera_truth`). If he let him, he can still
talk Rook out of signing (`rook_unsigned` / `rook_signed`). From then on she
stands on Tallow Street, by the paper box.

### The day he can't sleep
The next time he uses the bed he gets up again and cleans the revolver
(`_sleepless()`, `revolver_clean`, close-up in `assets/ui/closeups/`). He
wakes to a visitor (`_haunted()`, `pell_ghost`, `Apparition`). After that
the Inspector asks him something on Tallow Street (`tallow_vera`, from node `br`;
`brother_told`).

### Behind the oak door
Once `brother_told`, Rook can be talked into leaving his key (`rk_key` in
`pell.json`: `lair_open`). Waiting reloads the office empty (`nightly_key`), and
the oak door leads to `lair.tscn`. In `lair.gd` the room is free to explore until
he has seen both desks and the floor (`LOOKS`); then `_meeting()` runs as one
scene. Where he hides (`hid_left` / `hid_right`) decides which of them he sees.

What he wakes up to is chosen in `motel_room.gd`, `_wake_dialogue()`.
A one-door room like the office or the bar needs no script of its own: use
`interior.gd` and fill in its exports.

### The first night in the chair
The evening after the lair, Rook offers him the chair ("Sit down." sets the one-shot
flag `chair_sit`) and `appointments.gd` runs `_chair_night()`: three callers
(`chair_lisle`, `chair_vail`, `chair_halloran`), one empty line (`chair_name`), and what
follows. The answer is one of `name_lisle`, `name_vail`, `name_halloran`, `name_none`,
and Tallow Street reads those flags from the next evening on.

### Respect, and the man in the car
The evening after the chair (`chair_woke`), Tallow Street and the Bell treat him as the
Secretary: one-time `sec` nodes in each person's dialogue. Osk passes on a note
(`car_note`), and the parked car then opens `cough_car`, played over the close-up
`car_inside.png`. Anything important he doesn't ask about is
volunteered before the end.

### Two weeks, and the Inspector's appointment
Sleeping after the car plays `_weeks()` in `motel_room.gd`: three diary pages
(`closeups/diary_*.png`) with `weeks_1` to `weeks_3`, then `coat_new` swaps Derrick's
sheet for `derrick_coat_sheet.png`. The next evening is `_inspector()` in
`appointments.gd`. It sets `took_tomas` or `took_odile`, and that person leaves the Bell.

### Friday
The sleep after that sets `friday`. The Inspector is on the steps (`vera_steps`), a visitor
is in Derrick's chair (`_gloves_upstairs()` in `appointments.gd`), and the way down is open
(`_letter()` in `lair.gd`). The item `sallow_letter` can go to one of three people or stay
in his coat: `letter_given`, `letter_traded`, `letter_cough`, `letter_gloves` or `letter_kept`.

### The Inspector's hour
The evening after. `letter_given` decides which of two scenes it is: `_stand()` in
`appointments.gd` (`stand_*`, ends with `vera_knows`) or `_with_company()` in `lair.gd`
(`down_*`, ends with `vera_gone`). The letter can still be handed over that evening. Both
start from the steps (`vera_set`, one-shot `vera_go`) and nothing is saved until the scene
is over. Both lead to the same waking, `bottle_empty`.

### The step
The same evening, once he has knocked on Tallow Street (`rook_lamp`). `_on_the_step()` in
`city_motel.gd` plays it through (`step_*`); the choice is in `step_hand`, and nothing is
saved until `rook_scene`. Who is on the step or on Tallow Street the evening after is set in
`motel_wake_step`, and every way ends with `rook_woke`. A profile's `changes` may also swap
the mood or the photograph.

### The last night
With `rook_woke` the main doors are open and he can say good evening to anybody first
(nodes called `last`). `_last_night()` in `appointments.gd` saves once (`last_seen`), and
nothing is saved again until the ending starts. `_account()` in `lair.gd` plays the rest
(`last_*`) and leaves for the ending scene. An amount he was paid that is
said out loud down there must match `economy.json`; a test checks it.

### Endings
`data/story/endings.json` lists them in order, and the first one whose `requires` hold is
his; the last has none, so there is always one. `ending.tscn` plays it act by act (the
format is at the top of `ending.gd`), then its name and the credits (`EndCard`,
`credits.json`), and goes back to the main menu. It saves as it starts, so the last answer
stands, and deletes the save when it's over: another ending means another playthrough.
Which ones have been found is kept in `user://endings.json`, apart from the save. New ending: an entry above the last one, and
its conversation. `test_city.tscn -- ends` plays every one of them.

## Cutscene pictures
A line of dialogue can carry `"picture": "name"`. `assets/ui/closeups/name.png` (320x180)
comes up with that line, stays until another line changes it, and goes when the
conversation ends. `""` goes back to the room and `"black"` is just the dark. A scene can
put one up itself with `Location.picture()`, or keep it through several conversations with
`hold_picture()` and `put_away()`. The tests fail if a line asks for a picture that isn't
there.

## Questions and "Where was I?"
The desk's QUESTIONS tab (`Questions`, `data/story/questions.json`) gathers what
the player should know under plain questions: his conclusion on the front, clues on
the back, and a hint for each one missed. `data/story/recap.json` is the short
"Where was I?", first on that tab and shown once after Continue (`RecapCard`).
New story: add a recap line, and a clue or an answer.

## Reminders
Anyone who gave Derrick something to do repeats it when spoken to again: nodes
named `go_*`, `n_*`, `cups_left`, `have_book`, `waiting`. He reminds himself on
waking and at the bed. Give every new task a line like that.

## Money
All amounts are in `data/economy/economy.json`. Dialogue refers to them by id:
`"cost": "wine"` on a choice, `"effects": { "earn": "crate" }` for pay.
A few lines also say an amount out loud (Halloran, Osk, Tomas, Odile, the bed, the
last night): change those too if you change the number.
Balance: the lead is affordable without working; doing both jobs still can't
buy everything on night one; later nights earn 4 more than the rent. Unpaid
rent goes on a slate with a late fee. `test_city.tscn` fails if a change to
the file breaks this.
Flags starting `nightly_` are cleared when he sleeps, so jobs come back.

## Sound
`AudioManager` (autoload) plays everything. Which track plays in which scene:
`data/audio/music.json`. Moving between scenes with the same track keeps it
playing; otherwise they cross-fade. Effects: `AudioManager.sfx("door")`.
Volumes (master, music, ambience, effects) are in Settings > Sound and in the
pause menu, and are saved with the other settings.
The music and effects are placeholders rendered by `tools/generate_audio.gd`
(which OVERWRITES them). To use real recordings, put an .ogg, .mp3 or .wav in
`assets/audio/music/` and point `music.json` at it; it will loop by itself.
Effects keep their file names. The title track has a heartbeat every 1.2 s
(`Heartbeat.PERIOD`), and the screen's pulse is lined up with it.
A new scene needs a line in `music.json`: a test checks for it. (The endings each
name their own track in `endings.json`.)

## Title screen opening
`MenuIntro` runs once per launch and any key skips it. Its timings are the
constants at the top of `menu_intro.gd`, counted in heartbeats.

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
- `assets/backgrounds/tallow_street.png` 640x180, `bar.png`,
  `appointments.png` and `assembly_steps.png` 320x180;
  `assets/sprites/props/city/*.png`; `assets/ui/city_map.png` 198x64.
- `assets/ui/closeups/*.png` 320x180: cutscene pictures. The bottom third is under
  the text box.
The blood stream, rain, fog, neon signs and city lights are drawn in code.
The generators in `tools/` OVERWRITE their files: don't run them after real
art is in.

Desk photographs: `assets/ui/photos/*.png`, 44x54 with the white border
(placeholders from `tools/generate_portraits.gd`; `unknown.png` = not met yet).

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
