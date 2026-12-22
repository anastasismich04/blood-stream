extends Node
## Owns every key binding. Builds the InputMap from defaults at startup,
## then applies the player's overrides from the settings file.
## The Settings menu talks only to this script.

signal bindings_changed

const SECTION := "keybindings"

## Physical keys, so bindings work the same on any keyboard layout.
## Dialogue actions are separate from movement: same keys, different owner.
const DEFAULT_BINDINGS := {
	"move_up": [KEY_W],
	"move_down": [KEY_S],
	"move_left": [KEY_A],
	"move_right": [KEY_D],
	"interact": [KEY_E],
	"inventory": [KEY_I],
	"dialogue_up": [KEY_UP, KEY_W],
	"dialogue_down": [KEY_DOWN, KEY_S],
	"dialogue_confirm": [KEY_SPACE],
	"pause": [KEY_ESCAPE],
}

const ACTION_LABELS := {
	"move_up": "Move up",
	"move_down": "Move down",
	"move_left": "Move left",
	"move_right": "Move right",
	"interact": "Interact",
	"inventory": "Inventory",
	"dialogue_up": "Choice up",
	"dialogue_down": "Choice down",
	"dialogue_confirm": "Confirm",
	"pause": "Pause",
}

## Actions that are live at the same time may not share a key.
## Movement and dialogue never run together, so they may overlap (W/S).
const GROUPS := {
	"explore": ["move_up", "move_down", "move_left", "move_right", "interact", "inventory", "pause"],
	"dialogue": ["dialogue_up", "dialogue_down", "dialogue_confirm", "pause"],
}

## Escape always opens/closes menus; only Pause may use it.
const RESERVED := { KEY_ESCAPE: "pause" }

## var, not const, so tests can point at a scratch file.
var settings_path: String = "user://settings.cfg"

var _bindings: Dictionary = {}


func _ready() -> void:
	load_bindings()


func get_actions() -> Array:
	return DEFAULT_BINDINGS.keys()


func get_label(action: String) -> String:
	return ACTION_LABELS.get(action, action)


func get_keys(action: String) -> Array:
	return (_bindings.get(action, []) as Array).duplicate()


func key_name(keycode: int) -> String:
	return OS.get_keycode_string(keycode)


## Rebind one slot of an action (slot 0 = primary key, 1 = secondary).
## If another live action already uses the key, the two swap keys.
## Returns { "ok": bool, "swapped_with": String, "reason": String }.
func set_key(action: String, slot: int, keycode: int) -> Dictionary:
	var result := { "ok": false, "swapped_with": "", "reason": "" }
	if not DEFAULT_BINDINGS.has(action):
		result.reason = "unknown action"
		return result
	if RESERVED.has(keycode) and RESERVED[keycode] != action:
		result.reason = "%s is reserved" % key_name(keycode)
		return result

	var keys: Array = _bindings[action]
	slot = mini(slot, keys.size())  # can't leave a gap
	var old: int = keys[slot] if slot < keys.size() else -1

	# Same key already in this action's other slot: just swap slots.
	var own := keys.find(keycode)
	if own != -1 and own != slot:
		if old == -1:
			result.reason = "already bound here"
			return result
		keys[own] = old
	# Another live action has it: give that action our old key.
	for other in _peers(action):
		var j: int = _bindings[other].find(keycode)
		if j == -1:
			continue
		if old == -1:
			if _bindings[other].size() == 1:
				result.reason = "%s needs that key" % get_label(other)
				return result
			_bindings[other].remove_at(j)
		else:
			_bindings[other][j] = old
		result.swapped_with = other

	if slot < keys.size():
		keys[slot] = keycode
	else:
		keys.append(keycode)
	_apply()
	save_bindings()
	result.ok = true
	return result


## Remove a secondary key. The primary key (slot 0) can't be removed.
func clear_key(action: String, slot: int) -> bool:
	var keys: Array = _bindings.get(action, [])
	if slot < 1 or slot >= keys.size():
		return false
	keys.remove_at(slot)
	_apply()
	save_bindings()
	return true


func _peers(action: String) -> Array:
	var out: Array = []
	for group in GROUPS.values():
		if action in group:
			for a in group:
				if a != action and not a in out:
					out.append(a)
	return out


func reset_to_defaults() -> void:
	_bindings = DEFAULT_BINDINGS.duplicate(true)
	_apply()
	save_bindings()


func load_bindings() -> void:
	_bindings = DEFAULT_BINDINGS.duplicate(true)
	var cfg := ConfigFile.new()
	if cfg.load(settings_path) == OK:
		for action in DEFAULT_BINDINGS:
			if not cfg.has_section_key(SECTION, action):
				continue
			var saved: Variant = cfg.get_value(SECTION, action)
			if saved is Array and not saved.is_empty() and saved.all(func(k): return k is int):
				_bindings[action] = saved
	_apply()


func save_bindings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(settings_path)  # keep other sections (audio, video) intact
	for action in _bindings:
		cfg.set_value(SECTION, action, _bindings[action])
	var err := cfg.save(settings_path)
	if err != OK:
		push_error("InputManager: cannot save settings (%s)" % err)


func _apply() -> void:
	for action in _bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		for keycode in _bindings[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = keycode
			InputMap.action_add_event(action, ev)
	bindings_changed.emit()
