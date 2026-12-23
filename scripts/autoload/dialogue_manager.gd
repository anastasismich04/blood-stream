extends Node
## Runs conversations stored as JSON in res://data/dialogue/.
## Pure logic: it emits signals, and a dialogue box UI (built later) listens.
##
## File format:
## {
##   "id": "example", "start": "first",
##   "nodes": {
##     "first":  { "speaker": "Derrick", "text": "...", "next": "second" },
##     "second": { "speaker": "Derrick", "text": "...",
##                 "choices": [
##                   { "text": "...", "next": "x",
##                     "requires": { "flag_name": true },   # optional
##                     "set_flags": { "flag_name": true } } # optional
##                 ] },
##     "x": { "speaker": "Derrick", "text": "...", "set_flags": {...} }   # no next = end
##     "route": { "branches": [ { "requires": {...}, "next": "a" } ], "next": "b" }
##              # no text: jumps to the first branch whose flags match, else "next"
##   }
## }
## Lines and choices may also carry "effects", choices and branches "needs"
## (money, notes, trust...): see Investigation. A choice with "cost": "wine"
## (a price id from data/economy/economy.json, see Wallet) is
## shown with its price, greyed out when he can't afford it, and paid on pick.
## A line with "picture": "name" brings up a cutscene picture (PictureLayer).

signal dialogue_started(id: String)
## choices: Array of { "text", "index", "enabled" }, only the visible ones.
signal line_shown(speaker: String, text: String, choices: Array)
signal dialogue_ended(id: String)
## Just before the line that belongs to it. "" = back to the room.
signal picture_changed(id: String)

const DIALOGUE_DIR := "res://data/dialogue/"

var _data: Dictionary = {}
var _node_id: String = ""
var _mode_before: int = GameState.Mode.EXPLORE


func is_active() -> bool:
	return not _data.is_empty()


## Start by file name ("example") or full path.
func start(name_or_path: String) -> bool:
	if is_active():
		push_warning("DialogueManager: already in a conversation")
		return false
	var path := name_or_path if name_or_path.begins_with("res://") else DIALOGUE_DIR + name_or_path + ".json"
	var data := _load(path)
	if data.is_empty():
		return false
	_data = data
	_mode_before = GameState.mode
	GameState.mode = GameState.Mode.DIALOGUE
	dialogue_started.emit(_data.get("id", path))
	_enter(str(_data.get("start", "")))
	return true


## End the conversation now (e.g. a skipped cutscene).
func stop() -> void:
	if is_active():
		_end()


## Advance a line that has no choices.
func advance() -> void:
	if not is_active():
		return
	var node := _current()
	if not get_visible_choices().is_empty():
		return  # must pick a choice
	_enter(str(node.get("next", "")))


## Pick a choice by its original index (as given in line_shown).
func choose(index: int) -> void:
	if not is_active():
		return
	for c in get_visible_choices():
		if c.index == index and c.enabled:
			var choice: Dictionary = _current()["choices"][index]
			if choice.has("cost") and not Wallet.pay(str(choice.cost)):
				return
			Investigation.apply(choice.get("effects", {}))
			_apply_flags(choice.get("set_flags", {}))
			_enter(str(choice.get("next", "")))
			return
	push_warning("DialogueManager: choice %d not available" % index)


func get_visible_choices() -> Array:
	var out: Array = []
	var choices: Array = _current().get("choices", [])
	for i in choices.size():
		var c: Dictionary = choices[i]
		if not allowed(c):
			continue
		var text := str(c.get("text", ""))
		var enabled := true
		if c.has("cost"):
			var cost := Wallet.price(str(c.cost))
			text += " (%s)" % Wallet.text(cost)
			enabled = Wallet.can_afford(cost)
		out.append({ "text": text, "index": i, "enabled": enabled, "priced": c.has("cost") })
	return out


## Id of the conversation in progress ("" = none).
func current_id() -> String:
	return str(_data.get("id", "")) if is_active() else ""


func get_current_node_id() -> String:
	return _node_id


func _current() -> Dictionary:
	return (_data.get("nodes", {}) as Dictionary).get(_node_id, {})


func _enter(node_id: String) -> void:
	var nodes: Dictionary = _data.get("nodes", {})
	if node_id == "" or not nodes.has(node_id):
		if node_id != "":
			push_error("DialogueManager: missing node '%s'" % node_id)
		_end()
		return
	_node_id = node_id
	var node: Dictionary = nodes[node_id]
	if node.has("branches") and not node.has("text"):
		for b in node.branches:
			if allowed(b):
				_enter(str(b.get("next", "")))
				return
		_enter(str(node.get("next", "")))
		return
	_apply_flags(node.get("set_flags", {}))
	Investigation.apply(node.get("effects", {}))
	if node.has("picture"):
		picture_changed.emit(str(node.picture))
	line_shown.emit(str(node.get("speaker", "")), str(node.get("text", "")), get_visible_choices())


func _end() -> void:
	var id: String = _data.get("id", "")
	_data = {}
	_node_id = ""
	GameState.mode = _mode_before
	dialogue_ended.emit(id)


## Do an entry's "requires" and "needs" hold right now? (also used by Profiles)
func allowed(entry: Dictionary) -> bool:
	return _requirements_met(entry.get("requires", {})) and Investigation.meets(entry.get("needs", {}))


func _requirements_met(req: Dictionary) -> bool:
	for flag in req:
		if GameState.get_flag(flag) != req[flag]:
			return false
	return true


func _apply_flags(set_flags: Dictionary) -> void:
	for flag in set_flags:
		GameState.set_flag(flag, set_flags[flag])


func _load(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("DialogueManager: no dialogue file %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("nodes") or not parsed.has("start"):
		push_error("DialogueManager: bad dialogue file %s" % path)
		return {}
	return parsed
