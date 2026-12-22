extends Node
## Writes and reads the save file. One slot for now (Continue Game).
## Saves are JSON so they stay readable while we develop.

## Fired just before writing, so the live scene can store e.g. player position.
signal about_to_save
signal game_saved
signal game_loaded

const SAVE_VERSION := 1

## var, not const, so tests can point at a scratch file.
var save_path: String = "user://save_slot_0.json"


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func save_game() -> bool:
	about_to_save.emit()
	var data := {
		"version": SAVE_VERSION,
		"saved_at": Time.get_unix_time_from_system(),
		"state": GameState.to_dict(),
	}
	# Write to a temp file first, then swap, so a crash mid-write
	# never corrupts the existing save.
	var tmp_path := save_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: cannot write %s (%s)" % [tmp_path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	var err := DirAccess.rename_absolute(tmp_path, save_path)
	if err != OK:
		push_error("SaveManager: cannot move temp save into place (%s)" % err)
		return false
	game_saved.emit()
	return true


func load_game() -> bool:
	var data := _read()
	if data.is_empty():
		return false
	GameState.from_dict(data.get("state", {}))
	game_loaded.emit()
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(save_path)


## Summary for the menu (e.g. "Continue — 1h 12m"). Empty if no valid save.
func get_save_info() -> Dictionary:
	var data := _read()
	if data.is_empty():
		return {}
	var state: Dictionary = data.get("state", {})
	return {
		"saved_at": data.get("saved_at", 0),
		"playtime_seconds": state.get("playtime_seconds", 0.0),
		"current_scene": state.get("current_scene", ""),
	}


func _read() -> Dictionary:
	if not has_save():
		return {}
	var text := FileAccess.get_file_as_string(save_path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("SaveManager: save file is corrupt: %s" % save_path)
		return {}
	if int(parsed.get("version", 0)) > SAVE_VERSION:
		push_error("SaveManager: save is from a newer game version")
		return {}
	return parsed
