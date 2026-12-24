extends Node
## Live state of the current playthrough: story flags, location, input mode.
## Holds data only. File I/O lives in SaveManager.

signal mode_changed(new_mode: Mode, old_mode: Mode)
signal flag_changed(flag: String, value: Variant)

## Who owns the keyboard right now. Player movement only runs in EXPLORE,
## so dialogue navigation can never move Derrick.
## OVERLAY = inventory, document or pause screen open over the game.
enum Mode { MENU, EXPLORE, DIALOGUE, CUTSCENE, PAUSED, OVERLAY }

var mode: Mode = Mode.MENU:
	set = set_mode
var flags: Dictionary = {}
var current_scene: String = ""
var player_position: Vector2 = Vector2.ZERO
## Where to put Derrick in the next location ("office_door", "arrival"...).
## Set by the location he leaves; not saved (a save stores his position).
var spawn_point: String = ""
## How far down the street he was when he walked off the edge of it, so he
## walks into the next one at the same height. NAN = he came another way.
var crossing_y := NAN
var playtime_seconds: float = 0.0
## Item ids. Managed through the Inventory autoload; stored here so it saves.
var inventory: Array = []
## Money, unpaid rent and recent spending. Managed through Wallet.
var money: int = 0
var rent_owed: int = 0
var ledger: Array = []        # newest first: { "label", "by" }
## Which night in the City this is.
var night: int = 1
## Note ids and people's opinions. Managed through Investigation.
var intel: Array = []
var people: Dictionary = {}   # { "odile": { "trust": 1, "suspicion": 0 } }


func _process(delta: float) -> void:
	if mode in [Mode.EXPLORE, Mode.DIALOGUE, Mode.CUTSCENE, Mode.OVERLAY]:
		playtime_seconds += delta


func set_mode(new_mode: Mode) -> void:
	if new_mode == mode:
		return
	var old := mode
	mode = new_mode
	mode_changed.emit(new_mode, old)


func can_move() -> bool:
	return mode == Mode.EXPLORE


func set_flag(flag: String, value: Variant = true) -> void:
	flags[flag] = value
	flag_changed.emit(flag, value)


func get_flag(flag: String, default: Variant = false) -> Variant:
	return flags.get(flag, default)


## Fresh playthrough.
func reset() -> void:
	flags.clear()
	current_scene = ""
	player_position = Vector2.ZERO
	spawn_point = ""
	crossing_y = NAN
	playtime_seconds = 0.0
	inventory.clear()
	money = Wallet.start_money()
	rent_owed = 0
	ledger.clear()
	night = 1
	intel.clear()
	people.clear()
	mode = Mode.MENU


func to_dict() -> Dictionary:
	return {
		"flags": flags.duplicate(true),
		"current_scene": current_scene,
		"player_position": [player_position.x, player_position.y],
		"playtime_seconds": playtime_seconds,
		"inventory": inventory.duplicate(),
		"money": money,
		"rent_owed": rent_owed,
		"ledger": ledger.duplicate(true),
		"night": night,
		"intel": intel.duplicate(),
		"people": people.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	flags = (data.get("flags", {}) as Dictionary).duplicate(true)
	current_scene = str(data.get("current_scene", ""))
	var pos: Array = data.get("player_position", [0, 0])
	player_position = Vector2(float(pos[0]), float(pos[1])) if pos.size() == 2 else Vector2.ZERO
	playtime_seconds = float(data.get("playtime_seconds", 0.0))
	inventory = (data.get("inventory", []) as Array).duplicate()
	# older saves don't have these
	money = int(data.get("money", Wallet.start_money()))
	rent_owed = int(data.get("rent_owed", 0))
	ledger = (data.get("ledger", []) as Array).duplicate(true)
	night = int(data.get("night", 1))
	intel = (data.get("intel", []) as Array).duplicate()
	people = (data.get("people", {}) as Dictionary).duplicate(true)
